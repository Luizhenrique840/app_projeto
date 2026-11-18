
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoricoExerciciosView extends StatefulWidget {
  const HistoricoExerciciosView({super.key});

  @override
  State<HistoricoExerciciosView> createState() =>
      _HistoricoExerciciosViewState();
}

class _HistoricoExerciciosViewState
    extends State<HistoricoExerciciosView> {
  
  String _formatarData(dynamic valor) {
    if (valor == null || valor is! Timestamp) {
      return 'Data não disponível';
    }

    final data = valor.toDate().toLocal();

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();

    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$ano às $hora:$minuto';
  }

  @override
  Widget build(BuildContext context) {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Histórico de exercícios'),
        ),
        body: const Center(
          child: Text('Faça login para visualizar seu histórico.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de exercícios'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('registros_exercicios')
            .where('uid', isEqualTo: usuario.uid)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 12),
                    const Text('Erro ao carregar o histórico.'),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {});
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final registros = snapshot.data?.docs.toList() ?? [];

          // Organiza os registros do mais recente para o mais antigo.
          registros.sort((a, b) {
            final dataA = a.data()['dataRegistro'];
            final dataB = b.data()['dataRegistro'];

            final tempoA = dataA is Timestamp
                ? dataA.millisecondsSinceEpoch
                : 0;

            final tempoB = dataB is Timestamp
                ? dataB.millisecondsSinceEpoch
                : 0;

            return tempoB.compareTo(tempoA);
          });

          if (registros.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Nenhum exercício registrado ainda.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: registros.length,

            itemBuilder: (context, index) {
              final registro = registros[index].data();

              final nome = registro['nomeExercicio'] ?? 'Exercício';
              final series = registro['series'] ?? 0;
              final repeticoes = registro['repeticoes'] ?? 0;
              final carga = registro['carga'] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 3,

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.fitness_center,
                            color: Colors.blue,
                            size: 28,
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              nome.toString(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 25),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _informacao(
                            'Séries',
                            series.toString(),
                            Icons.repeat,
                          ),
                          _informacao(
                            'Repetições',
                            repeticoes.toString(),
                            Icons.format_list_numbered,
                          ),
                          _informacao(
                            'Carga',
                            '$carga kg',
                            Icons.monitor_weight,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _formatarData(registro['dataRegistro']),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _informacao(
    String titulo,
    String valor,
    IconData icone,
  ) {
    return Column(
      children: [
        Icon(icone, color: Colors.blue, size: 22),
        const SizedBox(height: 5),
        Text(
          titulo,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
