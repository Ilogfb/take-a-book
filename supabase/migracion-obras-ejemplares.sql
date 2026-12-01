begin;
-- Copias de seguridad (sin políticas: no se pueden leer desde la API)
create table if not exists public.backup_libros_20261201 as select * from public.libros;
create table if not exists public.backup_prestamos_previos_20261201 as select * from public.prestamos_previos;
alter table public.backup_libros_20261201 enable row level security;
alter table public.backup_prestamos_previos_20261201 enable row level security;

create table public.obras (
  id uuid primary key default gen_random_uuid(),
  codigo text unique not null,
  material text not null check (material in ('B','M','S')),
  titulo text not null,
  autor text,
  area text,
  created_at timestamptz not null default now()
);
alter table public.obras enable row level security;
create policy "obras: ver" on public.obras for select to authenticated using (true);
create policy "obras: gestionar" on public.obras for all to authenticated
  using (public.rol_actual() in ('admin','gestion')) with check (public.rol_actual() in ('admin','gestion'));
grant select, insert, update, delete on public.obras to authenticated;

alter table public.libros
  add column obra_id uuid references public.obras(id) on delete cascade,
  add column copia int, add column formato text, add column notas text, add column codigo_anterior text;

create temp table mig (codigo_ant text, obra_codigo text, material text, titulo text, autor text, area text, copia int, formato text, origen text, notas text) on commit drop;
insert into mig values
('LIB-001','B001','B','Administración de Compras y Abastecimientos','Johnson Leenders Flynn','General',1,'Copia','Biblioteca',null),
('LIB-002','B002','B','Administración de Operaciones (producción y cadena de suministro)','Chase, R., Jacobs, F. , Aquilano, N.','Logística',1,'Copia','Biblioteca',null),
('LIB-003','B003','B','Administración de Operaciones (conceptos y casos contemporáneos)','Schroeder. R., Meyer Goldstein, S., Rungtusanatham M.','General',1,'Original','Biblioteca','Planilla indicaba: 1 original / 2 copias. Falta confirmar cuál es original y cuál copia.'),
('LIB-004','B003','B','Administración de Operaciones (conceptos y casos contemporáneos)','Schroeder. R., Meyer Goldstein, S., Rungtusanatham M.','General',2,'Original','Biblioteca','Planilla indicaba: 1 original / 2 copias. Falta confirmar cuál es original y cuál copia.'),
('LIB-005','B003','B','Administración de Operaciones (conceptos y casos contemporáneos)','Schroeder. R., Meyer Goldstein, S., Rungtusanatham M.','General',3,'Original','Biblioteca','Planilla indicaba: 1 original / 2 copias. Falta confirmar cuál es original y cuál copia.'),
('LIB-006','B004','B','Administración de Recursos Humanos','Chiavenato, I.','General',1,'Original','Biblioteca',null),
('LIB-007','B005','B','Almacenes y centros de distribución. Manual para optimizar procesos y operaciones','Saldarriaga Restrepo, D.','General',1,'Original','Biblioteca',null),
('LIB-008','B006','B','Aspectos legales de la logística comercial y los contratos de servicio logísticos','Javier Andrés, Franco Zárate','Logística',1,'Copia','Biblioteca',null),
('LIB-009','B007','B','AUTOCAD 2020','Montaño la Cruz Anaya, F.','Informática',1,'Original','Biblioteca',null),
('LIB-010','B008','B','Automatismos Industriales','Castillo, J. M.','Automatización',1,'Original','Biblioteca',null),
('LIB-011','B009','B','Casos de negociación internacional','Llmazares, O.','General',1,'Original','Biblioteca',null),
('LIB-139','B009','B','Casos de negociación internacional','Llmazares, O.','General',2,'Original','Donación',null),
('LIB-012','B010','B','Centros logísticos. Planificación, promoción y gestión de los centros de actividades logísticas','Ragás, I.','General',1,'Original','Biblioteca',null),
('LIB-013','B011','B','Cómo plantear y resolver problemas / How to solve it','Polya, G.','Matemática',1,'Original','Biblioteca',null),
('LIB-014','M001','M','Concepto Logístico (Abastecimiento en la Ciudad de Bs.As)','Revista','Logística',1,'Original','Biblioteca',null),
('LIB-015','M001','M','Concepto Logístico (Abastecimiento en la Ciudad de Bs.As)','Revista','Logística',2,'Original','Biblioteca',null),
('LIB-016','M001','M','Concepto Logístico (Abastecimiento en la Ciudad de Bs.As)','Revista','Logística',3,'Original','Biblioteca',null),
('LIB-017','B012','B','Costos y gestión empresarial','Laporta Pomi, R.','General',1,'Original','Biblioteca',null),
('LIB-018','B013','B','Diccionario de Logística y SCM','Mora, L.','General',1,'Copia','Biblioteca',null),
('LIB-019','B014','B','Dirección Estratégica','Gerry Johnson Kevan Scholes Richard Whittington','General',1,'Original','Biblioteca',null),
('LIB-020','B015','B','Dirección Estratégica. Conceptos, técnicas y aplicaciones.','Grant, R.','General',1,'Copia','Biblioteca',null),
('LIB-021','B016','B','Distribution Resource Planning','Andres J. Martin','General',1,'Original','Biblioteca',null),
('LIB-022','B017','B','Ecommerce Evolved: The Essential Playbook to Build,Grow and Scale a Successful Ecommerce Business','Larrson, T.','General',1,'Original','Biblioteca',null),
('LIB-023','B018','B','Economía para no economistas','Departamento de Economía, FCS-UDELAR','Economía',1,'Original','Biblioteca',null),
('LIB-024','B019','B','El Diagnóstico Logístico','Anaya Tejero, J.','Logística',1,'Original','Biblioteca',null),
('LIB-025','B019','B','El Diagnóstico Logístico','Anaya Tejero, J.','Logística',2,'Original','Biblioteca',null),
('LIB-026','B019','B','El Diagnóstico Logístico','Anaya Tejero, J.','Logística',3,'Original','Biblioteca',null),
('LIB-027','B019','B','El Diagnóstico Logístico','Anaya Tejero, J.','Logística',4,'Original','Biblioteca',null),
('LIB-137','B019','B','El Diagnóstico Logístico','Anaya Tejero, J.','Logística',5,'Original','Donación',null),
('LIB-028','B020','B','El Liderazgo centrado en principios','Covey, S.','General',1,'Original','Biblioteca',null),
('LIB-029','B021','B','Elaboración de Informes de Diagnóstico Técnico: Una propuesta de pasos estructurados para elaborar un informe analítico (Spanish Edition)','Facility Management Latinoamerica','General',1,'Original','Biblioteca',null),
('LIB-030','B021','B','Elaboración de Informes de Diagnóstico Técnico: Una propuesta de pasos estructurados para elaborar un informe analítico (Spanish Edition)','Facility Management Latinoamerica','General',2,'Original','Biblioteca',null),
('LIB-031','B022','B','Estadística Descriptiva y Cálculos de Probabilidades','Isabel Castillo y Marta Guijarro','Estadística',1,'Original','Biblioteca',null),
('LIB-032','B022','B','Estadística Descriptiva y Cálculos de Probabilidades','Isabel Castillo y Marta Guijarro','Estadística',2,'Original','Biblioteca',null),
('LIB-033','B023','B','Estadística Inferencial: Aplicada a la economía, la contabilidad y la gestión adm.','Carlos Ernesto, Flores Tapia, Karla Lissette y Flores Cavallos','Estadística',1,'Original','Biblioteca',null),
('LIB-034','B024','B','Evaluación de Proyectos de Inversión','Julio César Porteiro','General',1,'Original','Biblioteca',null),
('LIB-035','B024','B','Evaluación de Proyectos de Inversión','Julio César Porteiro','General',2,'Original','Biblioteca',null),
('LIB-036','B025','B','Física Para la Ciencia y la Tecnología Vol 1 - 6ta Edición','Paul A. Tipler - Gene Mosca','Física',1,'Original','Biblioteca',null),
('LIB-037','B026','B','Física Para la Ciencia y la Tecnología Vol 2 - 6ta Edición','Paul A. Tipler - Gene Mosca','Física',1,'Original','Biblioteca',null),
('LIB-038','B027','B','Fundamentos de Gestión de Procesos de Negocio','Dumas, M., La Rosa, M., Mendling, J. y Reijers, H.','Administración',1,'Original','Biblioteca',null),
('LIB-039','B028','B','Fundamentos de la Administración de Inventarios','Muller, M.','General',1,'Original','Biblioteca',null),
('LIB-040','B029','B','Fundamentos de Marketing','Kotler, P. y Armstrong','General',1,'Original','Biblioteca',null),
('LIB-041','B029','B','Fundamentos de Marketing','Kotler, P. y Armstrong','General',2,'Original','Biblioteca',null),
('LIB-042','B030','B','Gestión de Inventarios. Gestión y control y aprovisionamiento.','Cruz Ferández, A.','General',1,'Original','Biblioteca',null),
('LIB-043','B031','B','Gestión de Inventarios. Una nueva fórmula de calcular la competitividad','Suárez Cervera, M.','General',1,'Original','Biblioteca',null),
('LIB-044','B032','B','Guía de Seguridad en Procesos de Almacenamiento y Manejo de Cargas','Rodríguez Roel, R.','General',1,'Original','Biblioteca',null),
('LIB-045','B032','B','Guía de Seguridad en Procesos de Almacenamiento y Manejo de Cargas','Rodríguez Roel, R.','General',2,'Original','Biblioteca',null),
('LIB-046','M002','M','Guía Logística y de Comercio Exterior 2011-2012','Revista','General',1,'Original','Biblioteca',null),
('LIB-047','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',1,'Original','Biblioteca',null),
('LIB-048','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',2,'Original','Biblioteca',null),
('LIB-049','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',3,'Original','Biblioteca',null),
('LIB-050','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',4,'Original','Biblioteca',null),
('LIB-051','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',5,'Original','Biblioteca',null),
('LIB-052','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',6,'Original','Biblioteca',null),
('LIB-053','M003','M','Guía Logística y de Comercio Exterior 2019','Revista','General',7,'Original','Biblioteca',null),
('LIB-054','M004','M','Guía Logística y de Comercio Exterior 2009-2019','Revista','General',1,'Original','Biblioteca',null),
('LIB-055','B033','B','INCOTERMS 2020','Cámara de Comercio del Uruguay','General',1,'Original','Biblioteca',null),
('LIB-056','B034','B','Ingeniería de la Automatización Industrial','Piedrafita Moreno, R.','Automatización',1,'Original','Biblioteca',null),
('LIB-057','B035','B','Intralogística - El corazón de la logística empresarial','Noachas, G.','General',1,'Original','Biblioteca','Planilla indicaba: Original y copia. Falta confirmar cuál es original y cuál copia.'),
('LIB-058','B035','B','Intralogística - El corazón de la logística empresarial','Noachas, G.','General',2,'Original','Biblioteca','Planilla indicaba: Original y copia. Falta confirmar cuál es original y cuál copia.'),
('LIB-059','B036','B','Introducción a la Microeconomía','Ahijado, M., Grau,P., Osuna, R., Cortés, S., Barrio, D.','Economía',1,'Original + CD','Biblioteca',null),
('LIB-060','B037','B','Inventarios: Manejo y Control','Salas, H.','General',1,'Original','Biblioteca',null),
('LIB-061','B037','B','Inventarios: Manejo y Control','Salas, H.','General',2,'Original','Biblioteca',null),
('LIB-062','B038','B','Inventory Management and Production Planning and Scheduling','Edward A. Silver David F. Pyke Rein Peterson','General',1,'Original','Biblioteca',null),
('LIB-063','B039','B','La Calidad en la Buena Administración','Ing. Kazuchika Sato','General',1,'Original','Biblioteca',null),
('LIB-151','B039','B','La Calidad en la Buena Administración','Ing. Kazuchika Sato','General',2,'Original','Donación',null),
('LIB-064','B040','B','La Calidad y Yo: Una experiencia para desarrollar a todo nivel','Crosby, P','General',1,'Original','Biblioteca',null),
('LIB-065','B041','B','La Logística en la empresa Agroambiental','Alonso, R.; Serrano, A. y Alarcon, S.','Logística',1,'Original','Biblioteca',null),
('LIB-066','B042','B','La meta: un proceso de mejora continua','Goldratt, E., Cox, J.','General',1,'Original','Biblioteca',null),
('LIB-067','B043','B','Laboratorio de Física','Hidalgo, M., Medina, J.','Física',1,'Original','Biblioteca',null),
('LIB-068','B044','B','Libro blanco de buenas prácticas en el mercado de la consultoría','Asociación Española de Empresas de Consultoría (AEC)','General',1,'Original','Biblioteca',null),
('LIB-069','B044','B','Libro blanco de buenas prácticas en el mercado de la consultoría','Asociación Española de Empresas de Consultoría (AEC)','General',2,'Original','Biblioteca',null),
('LIB-070','B045','B','Logística Aspectos Estrategicos','Martin Christopher','Logística',1,'Original','Biblioteca',null),
('LIB-071','B045','B','Logística Aspectos Estrategicos','Martin Christopher','Logística',2,'Original','Biblioteca',null),
('LIB-072','B046','B','Logística Comercial y Empresarial','Soret los Santos, I.','General',1,'Original','Biblioteca',null),
('LIB-073','B046','B','Logística Comercial y Empresarial','Soret los Santos, I.','General',2,'Original','Biblioteca',null),
('LIB-074','B047','B','Logística Comercial Internacional','Andres Castellanos Ramírez','General',1,'Original','Biblioteca',null),
('LIB-075','B047','B','Logística Comercial Internacional','Andres Castellanos Ramírez','General',2,'Original','Biblioteca',null),
('LIB-076','B047','B','Logística Comercial Internacional','Andres Castellanos Ramírez','General',3,'Original','Biblioteca',null),
('LIB-077','B048','B','Logística Contemporánea','Paul R. Murphy, Jr. A. Michael Knemeyer','Logística',1,'Original','Biblioteca',null),
('LIB-078','B049','B','Logística de almacenaje','Errasti, A.','Logística',1,'Original','Biblioteca',null),
('LIB-079','B049','B','Logística de almacenaje','Errasti, A.','Logística',2,'Original','Biblioteca',null),
('LIB-080','B049','B','Logística de almacenaje','Errasti, A.','Logística',3,'Original','Biblioteca',null),
('LIB-081','B049','B','Logística de almacenaje','Errasti, A.','Logística',4,'Original','Biblioteca',null),
('LIB-082','B050','B','Logística de Almacenamiento (2da Edición)','Escudero Serrano, M. José','Logística',1,'Original','Biblioteca',null),
('LIB-083','B051','B','Logística Empresarial Control y Planificación','Ronald H. Ballou','Logística',1,'Original','Biblioteca',null),
('LIB-084','B051','B','Logística Empresarial Control y Planificación','Ronald H. Ballou','Logística',2,'Original','Biblioteca',null),
('LIB-085','B052','B','Logística Integral (2da Edición)','Bureau Veritas Formacion','Logística',1,'Original','Biblioteca',null),
('LIB-086','B053','B','Logística matemática - La clave del éxito en la cadena de suministro','Silvera Escudero, R.','Matemática',1,'Original','Biblioteca',null),
('LIB-087','B053','B','Logística matemática - La clave del éxito en la cadena de suministro','Silvera Escudero, R.','Matemática',2,'Original','Biblioteca',null),
('LIB-088','B053','B','Logística matemática - La clave del éxito en la cadena de suministro','Silvera Escudero, R.','Matemática',3,'Original','Biblioteca',null),
('LIB-089','B054','B','Logistics & Supply Chain Management','Christopher, M.','General',1,'Copia','Biblioteca',null),
('LIB-090','B055','B','Manual de Mantenimiento. Ingeniería, Gestión y Organización','Pistarelli, A.','General',1,'Original','Biblioteca',null),
('LIB-091','B056','B','Manual de Normas de Seguridad y Salud en el Trabajo','Matias Pérez del Castillo Juan Diego Inthamoussu','Seguridad y Salud Laboral',1,'Original','Biblioteca',null),
('LIB-092','B056','B','Manual de Normas de Seguridad y Salud en el Trabajo','Matias Pérez del Castillo Juan Diego Inthamoussu','Seguridad y Salud Laboral',2,'Original','Biblioteca',null),
('LIB-093','B057','B','Manual del Transporte de Mercancías','Jaime Mira, David Soler','Transporte',1,'Copia','Biblioteca',null),
('LIB-094','B058','B','Manual para la preparación de proyectos de inversión y su evaluación','García, W., Caviglia, J., Jerouchalmi, I.','General',1,'Original','Biblioteca',null),
('LIB-095','B059','B','Marketing Avanzado en la práctica','Levy, A.','General',1,'Original','Biblioteca',null),
('LIB-096','B060','B','Marketing Empresarial','Kotler, P.','General',1,'Original','Biblioteca',null),
('LIB-097','B060','B','Marketing Empresarial','Kotler, P.','General',2,'Original','Biblioteca',null),
('LIB-098','B061','B','Mejoramiento de los Procesos de la Empresa','H. James Harrington','General',1,'Original','Biblioteca',null),
('LIB-099','B061','B','Mejoramiento de los Procesos de la Empresa','H. James Harrington','General',2,'Original','Biblioteca',null),
('LIB-100','B062','B','Modelación de Riesgos, Volumen 1','Mun, J.','General',1,'Original','Biblioteca',null),
('LIB-101','B063','B','Negocios Internacionales Ambientes y Operaciones','Daniels, Radebaugh, Sullivan','General',1,'Original','Biblioteca',null),
('LIB-102','S001','S','Norma ISO 31010: Gestión de riesgos - Técnicas de evaluación de riesgos','UNIT','General',1,'Original','Biblioteca',null),
('LIB-103','S001','S','Norma ISO 31010: Gestión de riesgos - Técnicas de evaluación de riesgos','UNIT','General',2,'Original','Biblioteca',null),
('LIB-104','S002','S','Norma ISO 45001:2018 - Sistema de Gestión de la Seguridad y Salud en el Trabajo','UNIT','Seguridad y Salud Laboral',1,'Original','Biblioteca',null),
('LIB-105','S002','S','Norma ISO 45001:2018 - Sistema de Gestión de la Seguridad y Salud en el Trabajo','UNIT','Seguridad y Salud Laboral',2,'Original','Biblioteca',null),
('LIB-106','B064','B','Optimización de la cadena logística','Sorlózano González, M.','Logística',1,'Original','Biblioteca',null),
('LIB-107','B065','B','Para qué sirve realmente la ética','Cortina, A.','General',1,'Original','Biblioteca',null),
('LIB-108','B066','B','Planeación y control de la Producción','Sipper, D; Bulfin Jr, R.','General',1,'Copia','Biblioteca',null),
('LIB-109','B067','B','Planificación de la docencia en la universidad - Elaboración de las guías docentes de las maestrías','Zabalza, M; Zabalza Cerdeiriña, M.','General',1,'Copia','Biblioteca',null),
('LIB-110','B068','B','Planificación, Organización y Gestion de Proyectos','Drudis, A.','General',1,'Copia','Biblioteca',null),
('LIB-111','B069','B','Precálculo - Matemáticas para el Cálculo','James Stewart, Lothar Redlin, Saleem Watson','Matemática',1,'Original','Biblioteca',null),
('LIB-112','B070','B','Principles of Inventory Management: When You Are Down to Four, Order More','John A. Muckstadt Amar Sapra','General',1,'Original','Biblioteca',null),
('LIB-113','B071','B','Profit first for ecommerce sellers: Transform your ecommerce business froma a Cash- Eating montser to a money','Macking Machine -Thomason, Cyndy','General',1,'Original','Biblioteca',null),
('LIB-114','B072','B','SCOR Supply Chain Operations Reference Model Book 1 and 2','APICS','General',1,'Original','Biblioteca',null),
('LIB-115','M005','M','Somos Uruguay - Número 82','Revista','General',1,'Original','Biblioteca',null),
('LIB-116','M006','M','Somos Uruguay - Canelones Exporta','Revista','General',1,'Original','Biblioteca',null),
('LIB-117','M007','M','Somos Uruguay - Empresarios a la Carga','Revista','General',1,'Original','Biblioteca',null),
('LIB-118','B073','B','Supply Chain Management (Gestión de la cadena de suministros)','Jorge H Chávez, Rodolfo Torres-Rabello','General',1,'Original','Biblioteca','Planilla indicaba: 2 Copias y 1 Original. Falta confirmar cuál es original y cuál copia.'),
('LIB-119','B073','B','Supply Chain Management (Gestión de la cadena de suministros)','Jorge H Chávez, Rodolfo Torres-Rabello','General',2,'Original','Biblioteca','Planilla indicaba: 2 Copias y 1 Original. Falta confirmar cuál es original y cuál copia.'),
('LIB-120','B073','B','Supply Chain Management (Gestión de la cadena de suministros)','Jorge H Chávez, Rodolfo Torres-Rabello','General',3,'Original','Biblioteca','Planilla indicaba: 2 Copias y 1 Original. Falta confirmar cuál es original y cuál copia.'),
('LIB-121','B074','B','Supply Chain Management: Strategy, planning and operation','Chopra, S. y Meindl, P.','General',1,'Original','Biblioteca',null),
('LIB-122','B075','B','Técnicas de almacén','Campo Varela, A., Hervás Exojo, A., Revilla Rivas, M.','General',1,'Copia','Biblioteca',null),
('LIB-123','B076','B','Teoría Clásica de Control Automático','Vinicio Moreano, G.; Tafur Sotelo, J.; Sánxhez Oñate, A.','General',1,'Original','Biblioteca',null),
('LIB-124','B077','B','Un Great Place to Work for all','Bush, Michael - Great Place to Work','Negocio - personas',1,'Original','Biblioteca',null),
('LIB-125','B078','B','Upgrade en Sistema y Tecnologías en Operaciones Logísticas','Cámara Empresaria de Operadores Logísticos','General',1,'Copia','Biblioteca',null),
('LIB-126','B078','B','Upgrade en Sistema y Tecnologías en Operaciones Logísticas','Cámara Empresaria de Operadores Logísticos','General',2,'Copia','Biblioteca',null),
('LIB-127','B079','B','Ventaja Competitiva - Creación y Sostenimiento de un desempeño superior','Porter, M.','General',1,'Original','Biblioteca',null),
('LIB-128','B080','B','Warehouse & Distribution Science','Bartholdi, J., Hackman, S.','General',1,'Copia','Biblioteca',null),
('LIB-129','B081','B','Warehouse Management: A complete guide to improving efficiency and minimizing costs in the Modern warehouse','Richards, G.','General',1,'Original','Biblioteca',null),
('LIB-130','B082','B','World Class Ware Housing and Material Handling','Frazelle, E.','General',1,'Original','Biblioteca',null),
('LIB-131','B083','B','Una propuesta para Elaboración de Informes Diagnósticos',null,'General',1,'Original','Donación',null),
('LIB-132','B084','B','Marketing Internacional (Tercera edición)','José Maria Moreno','Marketing',1,'Original','Donación',null),
('LIB-133','B085','B','Marketing avanzado','Alberto Levy','Marketing',1,'Original','Donación',null),
('LIB-134','B086','B','Administración Integral Producción de inventarios','Thomas Vollman, William Berry y Clay Whybark','Ingeniería Industrial',1,'Original','Donación',null),
('LIB-135','B087','B','Estrategias Competitivas (técnicas para el análisis Industriales y de la competencia )','Michael Porter','Liderazgo',1,'Original','Donación',null),
('LIB-136','B088','B','Estrategias de Liderazgo Competitivo','Arnoldo Hax y Nicolas ;Ajluf','Liderazgo',1,'Original','Donación',null),
('LIB-138','B089','B','Indicadores de Gestión y Cuadro de mando','Amado Salgueiro','Gestión',1,'Original','Donación',null),
('LIB-140','B090','B','Estadística de Venta','Jose Maria Riera','Marketing',1,'Original','Donación',null),
('LIB-141','B091','B','La PNL aplicada a la negociación','Chantal Selva','Marketing',1,'Original','Donación',null),
('LIB-142','B092','B','Introducción a la teoría de la Estadística',null,'Estadística',1,'Original','Donación',null),
('LIB-143','B093','B','Control de Producción con la hoja Electrónica','Ramón Escamilla','Gestión',1,'Original','Donación',null),
('LIB-144','B094','B','Business class','Bob Davis','Estrategia',1,'Original','Donación',null),
('LIB-145','B095','B','Ensayos en Finanzas de empresas','Ricardo Pascale','Marketing',1,'Original','Donación',null),
('LIB-146','B096','B','El cambio del Poder','Alvin Toffler','Estrategia',1,'Original','Donación',null),
('LIB-147','B097','B','El marketing segun Kotler','Philip Kotler','Marketing',1,'Original','Donación',null),
('LIB-148','B098','B','Dirección Financiera Planificación, Gestión y control','luis Diez Castro y Joaquín López','Gestión',1,'Original','Donación',null),
('LIB-149','B099','B','Estadística para los negocios de Economía','Paul Newbold','Estadística',1,'Original','Donación',null),
('LIB-150','B100','B','Física','Paul Tipler','Ciencia',1,'Original','Donación',null),
('LIB-152','B101','B','Mercadotecnia en Acción','Andrew Forman , David Cravens, Robert Woodruff','Marketing',1,'Original','Donación',null),
('LIB-153','B102','B','Comportamiento del consumidor','Leon Schiffman Leslie Lazar Kanuk','Marketing',1,'Original','Donación',null),
('LIB-154','B103','B','Casos prácticos de marketing','Jean Jacques','Marketing',1,'Original','Donación',null),
('LIB-155','B104','B','Mercadotecnia','Philip Kotler','Marketing',1,'Original','Donación',null),
('LIB-156','B105','B','Lo que dicen y no dicen los estados financieros','Angel Pérez Caballo','Administración',1,'Original','Donación',null),
('LIB-157','B106','B','Liderazgo de marcas','David AAker','Marketing',1,'Original','Donación',null),
('LIB-158','B107','B','Desarrollo con éxito de nuevos productos','David Allern','Marketing',1,'Original','Donación',null),
('LIB-159','B108','B','Cambian con éxito la Gama de productos','John Inness','Marketing',1,'Original','Donación',null),
('LIB-160','B109','B','La gestión de diseño en la empresa','José María Ivánez Gimeno','Marketing',1,'Original','Donación',null),
('LIB-161','B110','B','Introducción a la Estadística economía y empresarial','Javier Martin Pliego','Estadística',1,'Original','Donación',null);

insert into public.obras (codigo, material, titulo, autor, area)
select distinct on (obra_codigo) obra_codigo, material, titulo, autor, area from mig order by obra_codigo, copia;

update public.libros l
set codigo_anterior = m.codigo_ant, codigo = m.obra_codigo || '-' || m.copia, obra_id = o.id,
    copia = m.copia, formato = m.formato, origen = m.origen, notas = m.notas
from mig m join public.obras o on o.codigo = m.obra_codigo
where l.codigo = m.codigo_ant;

alter table public.libros alter column obra_id set not null, alter column copia set not null, alter column formato set default 'Original';
alter table public.libros add constraint ejemplares_obra_copia_unique unique (obra_id, copia);
drop view if exists public.disponibilidad;
alter table public.libros drop column titulo, drop column autor, drop column area, drop column tipo;
alter table public.libros rename to ejemplares;
alter table public.peticiones rename column libro_id to ejemplar_id;
alter table public.movimientos rename column libro_id to ejemplar_id;
alter table public.prestamos_previos rename column libro_id to ejemplar_id;

create view public.disponibilidad with (security_invoker = true) as
select o.codigo, o.titulo, o.autor, o.material,
       count(e.id) as total, count(*) filter (where e.estado = 'disponible') as disponibles
from public.obras o left join public.ejemplares e on e.obra_id = o.id
group by o.id;
grant select on public.disponibilidad to authenticated;

select (select count(*) from public.obras) as obras, (select count(*) from public.ejemplares) as ejemplares,
       (select count(*) from public.ejemplares where estado='prestado') as prestados,
       (select count(*) from public.prestamos_previos) as con_detalle,
       (select count(*) from public.ejemplares where obra_id is null) as huerfanos;
commit;
