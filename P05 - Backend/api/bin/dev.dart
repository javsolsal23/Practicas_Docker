import 'dart:async';
import 'dart:io';

// ===================================
// CONFIGURACIÓN
// ===================================

const _pollInterval = Duration(milliseconds: 500);
const _debounceDuration = Duration(milliseconds: 400);

const _ignoredDirectories = {'.dart_tool', '.git', 'build', 'coverage'};

const _watchedProjectFiles = {
  'pubspec.yaml',
  'pubspec.lock',
  'analysis_options.yaml',
};

// ===================================
// SUPERVISOR
// ===================================

Future<void> main() async {
  bool stopping = false;

  Process? applicationProcess;
  Process? commandProcess;

  // Fotografía inicial de los archivos del proyecto.
  var snapshot = await _scanProject();

  final subscriptions = <StreamSubscription<ProcessSignal>>[];

  // ---------------------------------
  // Gestionar señales de parada.
  // ---------------------------------

  void requestStop(ProcessSignal signal) {
    if (stopping) return;

    stopping = true;

    stdout.writeln('\nDeteniendo supervisor...');

    commandProcess?.kill(ProcessSignal.sigterm);
    applicationProcess?.kill(ProcessSignal.sigterm);
  }

  subscriptions.add(ProcessSignal.sigterm.watch().listen(requestStop));

  subscriptions.add(ProcessSignal.sigint.watch().listen(requestStop));

  // ---------------------------------
  // Ejecutar comandos Dart.
  // ---------------------------------

  Future<int> runDartCommand(List<String> arguments) async {
    if (stopping) return -1;

    try {
      final process = await Process.start(
        Platform.resolvedExecutable,
        arguments,
        mode: ProcessStartMode.inheritStdio,
      );

      commandProcess = process;

      final exitCode = await process.exitCode;

      if (identical(commandProcess, process)) {
        commandProcess = null;
      }

      return exitCode;
    } catch (error) {
      commandProcess = null;

      stderr.writeln('Error ejecutando Dart: $error');

      return -1;
    }
  }

  // ---------------------------------
  // Detener la API sin detener Docker.
  // ---------------------------------

  Future<void> stopApplication(String reason) async {
    final process = applicationProcess;

    if (process == null) return;

    applicationProcess = null;

    stdout.writeln('\nDeteniendo API: $reason');

    final exitCode = process.exitCode;

    process.kill(ProcessSignal.sigterm);

    try {
      await exitCode.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      stderr.writeln('La API no respondió. Forzando cierre.');

      process.kill(ProcessSignal.sigkill);

      await exitCode;
    }

    stdout.writeln('Proceso de API detenido.');
  }

  // ---------------------------------
  // Iniciar la API.
  // ---------------------------------

  Future<void> startApplication() async {
    if (applicationProcess != null || stopping) return;

    try {
      stdout.writeln('\nIniciando API Shelf...');

      final process = await Process.start(Platform.resolvedExecutable, [
        'run',
        '--enable-vm-service',
        'bin/dev_server.dart',
      ], mode: ProcessStartMode.inheritStdio);

      applicationProcess = process;

      unawaited(
        process.exitCode.then((code) {
          if (identical(applicationProcess, process)) {
            applicationProcess = null;
          }

          if (!stopping) {
            stderr.writeln('\nLa API finalizó con código $code.');
            stderr.writeln('El supervisor continúa activo.');
          }
        }),
      );
    } catch (error) {
      stderr.writeln('No se pudo iniciar la API: $error');
    }
  }

  // ---------------------------------
  // Esperar cambios en cualquier
  // archivo Dart del proyecto.
  // ---------------------------------

  Future<Map<String, String>> waitForProjectChange(
    Map<String, String> previous,
  ) async {
    while (!stopping) {
      await Future.delayed(_pollInterval);

      final current = await _scanProject();

      if (!_sameSnapshot(previous, current)) {
        // Esperar a que termine el guardado.
        await Future.delayed(_debounceDuration);

        return _scanProject();
      }
    }

    return previous;
  }

  // ===================================
  // INICIO DEL SUPERVISOR
  // ===================================

  stdout.writeln('======================================');
  stdout.writeln('SUPERVISOR DE DESARROLLO DART');
  stdout.writeln('======================================');
  stdout.writeln('Vigilancia recursiva activada.');
  stdout.writeln('Directorios: bin/, lib/, test/...');
  stdout.writeln('Análisis automático de todo el proyecto.');
  stdout.writeln('======================================');

  bool dependenciesChanged = true;

  try {
    while (!stopping) {
      // ---------------------------------
      // 1. Resolver dependencias.
      // ---------------------------------

      if (dependenciesChanged) {
        stdout.writeln('\nResolviendo dependencias...');

        final result = await runDartCommand(['pub', 'get']);

        if (stopping) break;

        if (result != 0) {
          stderr.writeln('No se pudieron resolver las dependencias.');

          stdout.writeln('Esperando cambios para volver a intentarlo...');

          snapshot = await waitForProjectChange(snapshot);

          continue;
        }

        // Actualizar la fotografía después de pub get.
        snapshot = await _scanProject();

        dependenciesChanged = false;
      }

      // ---------------------------------
      // 2. Analizar todo el proyecto.
      // ---------------------------------

      stdout.writeln('\nAnalizando el proyecto completo...');

      final beforeAnalysis = snapshot;

      final analysisResult = await runDartCommand(['analyze']);

      if (stopping) break;

      final afterAnalysis = await _scanProject();

      // Si hubo cambios durante el análisis,
      // repetirlo con los archivos actualizados.
      if (!_sameSnapshot(beforeAnalysis, afterAnalysis)) {
        final manifestChanged = _dependenciesChanged(
          beforeAnalysis,
          afterAnalysis,
        );

        snapshot = afterAnalysis;

        if (manifestChanged) {
          await stopApplication('Cambios en las dependencias.');
          dependenciesChanged = true;
        }

        continue;
      }

      snapshot = afterAnalysis;

      // ---------------------------------
      // 3. Gestionar el resultado.
      // ---------------------------------

      if (analysisResult == 0) {
        stdout.writeln('\nAnálisis completado: sin errores ni advertencias.');

        if (applicationProcess == null) {
          await startApplication();
        } else {
          stdout.writeln(
            'La API continúa ejecutándose. '
            'shelf_hotreload gestiona la recarga.',
          );
        }
      } else {
        stderr.writeln('\nSe han encontrado problemas en el proyecto.');

        await stopApplication(
          'El análisis ha detectado errores o advertencias.',
        );

        stdout.writeln('Corrige el código y guarda para volver a intentarlo.');
      }

      // ---------------------------------
      // 4. Esperar modificaciones.
      // ---------------------------------

      final previousSnapshot = snapshot;

      snapshot = await waitForProjectChange(previousSnapshot);

      if (stopping) break;

      final changedPaths = _changedPaths(previousSnapshot, snapshot);

      if (changedPaths.isEmpty) continue;

      stdout.writeln('\nCambios detectados:');

      for (final path in changedPaths) {
        stdout.writeln('  - $path');
      }

      // Comprobar si han cambiado dependencias.
      if (_dependenciesChanged(previousSnapshot, snapshot)) {
        await stopApplication('Se han modificado las dependencias.');

        dependenciesChanged = true;
      }

      stdout.writeln('\nVolviendo a analizar el proyecto...');
    }
  } finally {
    // ---------------------------------
    // LIBERAR RECURSOS.
    // ---------------------------------

    final command = commandProcess;

    if (command != null) {
      commandProcess = null;

      command.kill(ProcessSignal.sigterm);

      await command.exitCode;
    }

    await stopApplication('Cierre del supervisor.');

    for (final subscription in subscriptions) {
      await subscription.cancel();
    }

    stdout.writeln('Supervisor finalizado.');
  }
}

// ===================================
// EXPLORACIÓN RECURSIVA DEL PROYECTO
// ===================================

Future<Map<String, String>> _scanProject() async {
  final files = <String, String>{};

  final root = Directory.current.absolute;
  final rootPath = root.path;

  Future<void> scanDirectory(Directory directory) async {
    try {
      await for (final entity in directory.list(followLinks: false)) {
        // Entrar en los subdirectorios.
        if (entity is Directory) {
          final name = entity.path.split(Platform.pathSeparator).last;

          if (_ignoredDirectories.contains(name)) {
            continue;
          }

          await scanDirectory(entity);

          continue;
        }

        // Ignorar enlaces simbólicos y otros elementos.
        if (entity is! File) continue;

        final absolutePath = entity.absolute.path;

        final relativePath = absolutePath
            .substring(rootPath.length + 1)
            .replaceAll(Platform.pathSeparator, '/');

        final isDartFile = relativePath.endsWith('.dart');

        final isProjectFile = _watchedProjectFiles.contains(relativePath);

        if (!isDartFile && !isProjectFile) {
          continue;
        }

        try {
          final stat = await entity.stat();

          files[relativePath] = [
            stat.size,
            stat.modified.microsecondsSinceEpoch,
            stat.changed.microsecondsSinceEpoch,
          ].join(':');
        } on FileSystemException {
          // El archivo pudo cambiar mientras se examinaba.
          continue;
        }
      }
    } on FileSystemException catch (error) {
      stderr.writeln('No se pudo inspeccionar ${directory.path}: $error');
    }
  }

  await scanDirectory(root);

  return files;
}

// ===================================
// COMPARAR ESTADOS DEL PROYECTO
// ===================================

bool _sameSnapshot(Map<String, String> first, Map<String, String> second) {
  if (first.length != second.length) {
    return false;
  }

  for (final entry in first.entries) {
    if (second[entry.key] != entry.value) {
      return false;
    }
  }

  return true;
}

// Detectar archivos añadidos, modificados o eliminados.
List<String> _changedPaths(
  Map<String, String> previous,
  Map<String, String> current,
) {
  final paths = <String>{...previous.keys, ...current.keys};

  final changed = paths
      .where((path) => previous[path] != current[path])
      .toList();

  changed.sort();

  return changed;
}

// Comprobar cambios en las dependencias.
bool _dependenciesChanged(
  Map<String, String> previous,
  Map<String, String> current,
) {
  return previous['pubspec.yaml'] != current['pubspec.yaml'] ||
      previous['pubspec.lock'] != current['pubspec.lock'];
}
