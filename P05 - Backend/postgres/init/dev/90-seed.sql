INSERT INTO public.elementos (nombre)
VALUES
    ('Pyro'),
    ('Hydro'),
    ('Anemo'),
    ('Electro'),
    ('Dendro'),
    ('Cryo'),
    ('Geo')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO public.personajes (nombre, rareza, arma, id_elemento)
VALUES
    ('Hu Tao', 5, 'Lanza', (SELECT id FROM public.elementos WHERE nombre = 'Pyro')),
    ('Furina', 5, 'Espada', (SELECT id FROM public.elementos WHERE nombre = 'Hydro')),
    ('Kazuha', 5, 'Espada', (SELECT id FROM public.elementos WHERE nombre = 'Anemo')),
    ('Raiden Shogun', 5, 'Lanza', (SELECT id FROM public.elementos WHERE nombre = 'Electro')),
    ('Nahida', 5, 'Catalizador', (SELECT id FROM public.elementos WHERE nombre = 'Dendro')),
    ('Ganyu', 5, 'Arco', (SELECT id FROM public.elementos WHERE nombre = 'Cryo')),
    ('Zhongli', 5, 'Lanza', (SELECT id FROM public.elementos WHERE nombre = 'Geo'))
ON CONFLICT (nombre) DO NOTHING;