
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:app_projeto/controller/favoritos_controller.dart';

import 'detalhes_treino_view.dart';
import 'cadastro_treino_view.dart';

class TreinosView extends StatefulWidget {
  const TreinosView({super.key});

  @override
  State<TreinosView> createState() => _TreinosViewState();
}

class _TreinosViewState extends State<TreinosView> {

  Color _corPorGrupo(String grupo) {
    switch (grupo) {
      case 'Peito':
        return Colors.red;
      case 'Costas':
        return Colors.blue;
      case 'Pernas':
        return Colors.green;
      case 'Ombros':
        return Colors.orange;
      case 'Braços':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  IconData _iconePorGrupo(String grupo) {
    switch (grupo) {
      case 'Peito':
        return Icons.fitness_center;
      case 'Costas':
        return Icons.accessibility_new;
      case 'Pernas':
        return Icons.directions_run;
      case 'Ombros':
        return Icons.sports_gymnastics;
      case 'Braços':
        return Icons.sports;
      default:
        return Icons.sports_gymnastics;
    }
  }

  @override
  Widget build(BuildContext context) {

    final usuario = FirebaseAuth.instance.currentUser;
    final favoritos = TreinosDados.favoritos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Treinos'),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CadastroTreinoView(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Escolha seu treino',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Selecione o grupo muscular que deseja treinar.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: usuario == null
                  ? const Center(
                      child: Text('Faça login para visualizar seus treinos.'),
                    )
                  : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('treinos')
                          .where('uid', isEqualTo: usuario.uid)
                          .snapshots(),

                      builder: (context, snapshot) {

                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Erro ao carregar os treinos.',
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () {
                                    setState(() {});
                                  },
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        // Treinos predefinidos
                        final List<Map<String, dynamic>> treinos = [
                          ...TreinosDados.treinos,
                        ];

                        // Treinos cadastrados no Firestore
                        final documentos = snapshot.data?.docs ?? [];

                        for (final documento in documentos) {
                          final dados = documento.data();

                          final grupo = dados['grupoMuscular'] as String? ?? '';

                          treinos.add({
                            ...dados,
                            'id': documento.id,
                            'cor': _corPorGrupo(grupo),
                            'icone': _iconePorGrupo(grupo),
                          });
                        }

                        if (treinos.isEmpty) {
                          return const Center(
                            child: Text('Nenhum treino encontrado.'),
                          );
                        }

                        return ListView.builder(
                          itemCount: treinos.length,

                          itemBuilder: (context, index) {

                            final treino = treinos[index];

                            final isFavorito = favoritos.any(
                              (item) => item['nome'] == treino['nome'],
                            );

                            return Card(
                              margin: const EdgeInsets.only(bottom: 15),

                              child: ListTile(
                                contentPadding: const EdgeInsets.all(15),

                                leading: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: treino['cor'],
                                  child: Icon(
                                    treino['icone'],
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),

                                title: Text(
                                  treino['nome'],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(treino['descricao']),
                                ),

                                trailing: IconButton(
                                  tooltip: isFavorito
                                      ? 'Remover dos favoritos'
                                      : 'Adicionar aos favoritos',

                                  icon: Icon(
                                    isFavorito
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isFavorito
                                        ? Colors.red
                                        : Colors.grey,
                                  ),

                                  onPressed: () {
                                    setState(() {
                                      if (isFavorito) {
                                        favoritos.removeWhere(
                                          (item) =>
                                              item['nome'] == treino['nome'],
                                        );
                                      } else {
                                        favoritos.add(treino);
                                      }
                                    });
                                  },
                                ),

                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DetalhesTreinoView(
                                            treino: treino,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,

        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, 'telainicial');
          } else if (index == 2) {
            Navigator.pushNamed(context, 'exercicios');
          } else if (index == 3) {
            Navigator.pushNamed(context, 'favoritos');
          } else if (index == 4) {
            Navigator.pushNamed(context, 'perfil');
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Treinos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Exercícios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
