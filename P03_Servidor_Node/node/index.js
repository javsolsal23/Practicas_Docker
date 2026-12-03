import express from 'express'
//import mongoose from 'mongoose'

//const Animal = mongoose.model('Animal', new mongoose.Schema({
  //tipo: String,
 // estado: String,
//}))



const app = express()

//mongoose.connect('mongodb://usuario:password@servidor:puerto/miapp?authSource=admin')

app.get('/', async (_req, res) => {
  console.log('listando... ')
  //const animales = await Animal.find();
  return res.send('Hola mundo')
})


app.get('/alumno/:id', async (_req, res) => {
  const id = _req.params.id;
  console.log('Consultando alumno $()... ')
  //const animales = await Animal.find();
  return res.send(`Alumno favorito ${id}`)
})


app.get('/random', (_req, res) => {
  const numero = Math.floor(Math.random() * 100) + 1
  return res.send(String(numero))
})

app.get('/date', (_req, res) => {
  const fecha = new Date().toLocaleDateString('es-ES', {
    timeZone: 'Europe/Madrid',
  })

  return res.send(fecha)
})

app.get('/examenes/:id', (req, res) => {
  const id = req.params.id

  switch (id) {
    case '1':
      return res.send('19/11/2026 Examen SGE')
    case '2':
      return res.send('23/11/2026 Examen AC')
    case '3':
      return res.send('27/11/2026 IPE')
    case '4':
      return res.send('4/12/2026 Examen PSP')
    default:
      return res.status(404).send('No hay examen con ese id')
  }
})

app.get('/examenes', (req, res) => {
  const nombre = req.query.nombre


  switch (nombre.trim().toLowerCase()) {
    case 'psp':
      return res.send('4/12/2026 Examen PSP')
    case 'acceso a datos':
      return res.send('23/11/2026 Examen AC')
    case 'ipe':
      return res.send('27/11/2026 IPE 2')
    case 'sge':
      return res.send('19/11/2026 Examen SGE')
    default:
      return res.status(404).send('Examen no encontrado')
  }
})


app.get('/suma', (req, res) => {
  const a = Number(req.query.a)
  const b = Number(req.query.b)
  return res.send(String(a + b))
})

app.get('/resta', (req, res) => {
  const a = Number(req.query.a)
  const b = Number(req.query.b)
  return res.send(String(a - b))
})

app.get('/comparar', (req, res) => {
  const a = req.query.a
  const b = req.query.b

  return res.send(a == b)
})

//app.get('/crear', async (_req, res) => {
 // console.log('creando...')
 // await Animal.create({ tipo: 'animalico', estado: 'Feliz' })
 // return res.send('ok')
//})

app.listen(3000, () => console.log('listening...'))