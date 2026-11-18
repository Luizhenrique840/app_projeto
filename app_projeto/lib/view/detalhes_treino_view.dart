
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_projeto/controller/treinos_controller.dart';
import 'package:app_projeto/controller/treino_selecionado_controller.dart';

class DetalhesTreinoView extends StatelessWidget {
  final Map<String, dynamic> treino;

  const DetalhesTreinoView({
    super.key,
    required this.treino,
  });

  Future<void> _excluirTreino(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir treino'),
          content: Text(
            'Tem certeza que deseja excluir o treino '
            '"${treino['nome']}"?\n\nEssa ação não poderá ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    final id = treino['id'];

    if (id is! String || id.isEmpty) return;

    try {
      await FirebaseFirestore.instance
          .collection('treinos')
          .doc(id)
          .delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Treino excluído com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao excluir treino: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final exerciciosFirestore = treino['exercicios'];

    final List<Map<String, dynamic>> exercicios;

    if (exerciciosFirestore is List &&
        exerciciosFirestore.isNotEmpty) {
      exercicios = exerciciosFirestore
          .map((exercicio) => Map<String, dynamic>.from(exercicio as Map))
          .toList();
    } else {
      exercicios = TreinosController.obterExercicios(
        treino['nome'] as String,
      ).map((exercicio) {
        return Map<String, dynamic>.from(exercicio);
      }).toList();
    }

    final corTreino = treino['cor'] as Color;

    final bool podeExcluir =
        treino['id'] is String && (treino['id'] as String).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Treino'),
        actions: [
          if (podeExcluir)
            IconButton(
              onPressed: () => _excluirTreino(context),
              icon: const Icon(Icons.delete_outline),
              color: Colors.red,
              tooltip: 'Excluir treino',
            ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: corTreino,
                      child: Icon(
                        treino['icone'] as IconData,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            treino['nome'] as String,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            treino['descricao'] as String,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  TreinoSelecionadoController.treinoSelecionado = treino;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    'telainicial',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Selecionar este treino'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Exercícios do treino',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${exercicios.length} exercícios cadastrados',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: exercicios.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum exercício cadastrado neste treino.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: exercicios.length,

                      itemBuilder: (context, index) {
                        final exercicio = exercicios[index];

                        final series = exercicio['series'];
                        final repeticoes = exercicio['repeticoes'];

                        final String informacoes;

                        if (series is num && repeticoes is num) {
                          informacoes =
                              '$series séries × $repeticoes repetições';
                        } else {
                          informacoes =
                              series?.toString() ?? 'Não informado';
                        }

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  corTreino.withValues(alpha: 0.15),

                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: corTreino,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            title: Text(
                              exercicio['nome']?.toString() ??
                                  'Exercício sem nome',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            subtitle: Text(informacoes),

                            trailing: const Icon(
                              Icons.fitness_center,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
