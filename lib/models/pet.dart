/// Registro do pet shop. O [id] é gerado pela API; fica nulo apenas
/// enquanto o registro ainda não foi cadastrado.
class Pet {
  final int? id;
  final String nome;
  final String especie;
  final String tutor;

  const Pet({
    this.id,
    required this.nome,
    required this.especie,
    required this.tutor,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as int,
      nome: json['nome'] as String,
      especie: json['especie'] as String,
      tutor: json['tutor'] as String,
    );
  }

  /// Corpo enviado à API (o id vai na URL, não no corpo).
  Map<String, dynamic> toJson() => {
        'nome': nome,
        'especie': especie,
        'tutor': tutor,
      };
}
