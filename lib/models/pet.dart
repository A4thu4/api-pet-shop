/// Registro do pet shop. O [id] identifica o registro para que a edição
/// substitua o item existente em vez de criar uma duplicata.
class Pet {
  final String id;
  final String nome;
  final String especie;
  final String tutor;

  const Pet({
    required this.id,
    required this.nome,
    required this.especie,
    required this.tutor,
  });
}
