/* Colecciones de la base de evaluacion docente: cuestionarios (las preguntas) y evaluaciones (una respuesta de un estudiante sobre el docente de una seccion) */
db = db.getSiblingDB('evaluacion');
db.cuestionarios.drop();
db.evaluaciones.drop();
db.createCollection('cuestionarios');
db.createCollection('evaluaciones');
db.cuestionarios.insertOne({ _id: 1, nombre: 'Evaluacion docente', escala: '1 a 5', preguntas: [
  { numero: 1, texto: 'El docente domina los temas de la asignatura' },
  { numero: 2, texto: 'El docente explica con claridad' },
  { numero: 3, texto: 'El docente cumple con el horario de clase' },
  { numero: 4, texto: 'El docente evalua de acuerdo a lo explicado' },
  { numero: 5, texto: 'El docente atiende las dudas de los estudiantes' }
] });
db.evaluaciones.createIndex({ id_seccion: 1, cuenta_estudiante: 1 }, { unique: true });
db.evaluaciones.createIndex({ fecha: 1 });
print('Colecciones creadas: ' + db.getCollectionNames().join(', '));
