
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroTreinoView extends StatefulWidget {
  const CadastroTreinoView({super.key});

  @override
  State<CadastroTreinoView> createState() => _CadastroTreinoViewState();
}

class _CadastroTreinoViewState extends State<CadastroTreinoView> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _duracaoController = TextEditingController();
  final _exercicioController = TextEditingController();

  final _seriesController = TextEditingController(text: '3');
  final _repeticoesController = TextEditingController(text: '10');

  String? _grupoMuscular;

  bool _carregando = false;

  final List<Map<String, dynamic>> _exerciciosAdicionados = [];

  final List<String> _gruposMusculares = [
    'Peito',
    'Costas',
    'Pernas',
    'Ombros',
    'Braços',
    'Corpo inteiro',
  ];

  final Map<String, List<String>> _exerciciosPorGrupo = {
    'Peito': [
      'Supino reto',
      'Supino inclinado',
      'Crucifixo',
      'Crossover',
    ],
    'Costas': [
      'Puxada alta',
      'Remada baixa',
      'Remada curvada',
      'Levantamento terra',
    ],
    'Pernas': [
      'Agachamento',
      'Leg press',
      'Cadeira extensora',
      'Mesa flexora',
      'Panturrilha em pé',
    ],
    'Ombros': [
      'Elevação lateral',
      'Desenvolvimento',
    ],
    'Braços': [
      'Rosca direta',
      'Rosca martelo',
      'Tríceps pulley',
    ],
    'Corpo inteiro': [
      'Agachamento',
      'Supino reto',
      'Remada curvada',
      'Desenvolvimento',
      'Levantamento terra',
    ],
  };

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _duracaoController.dispose();
    _exercicioController.dispose();
    _seriesController.dispose();
    _repeticoesController.dispose();
    super.dispose();
  }

  void _adicionarExercicio() {
    final nomeExercicio = _exercicioController.text.trim();

    if (nomeExercicio.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o nome do exercício.'),
        ),
      );
      return;
    }

    final series = int.tryParse(_seriesController.text);
    final repeticoes = int.tryParse(_repeticoesController.text);

    if (series == null || series <= 0 ||
        repeticoes == null || repeticoes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe séries e repetições válidas.'),
        ),
      );
      return;
    }

    if (_exerciciosAdicionados.any(
      (exercicio) =>
          (exercicio['nome'] as String).toLowerCase() ==
          nomeExercicio.toLowerCase(),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esse exercício já foi adicionado ao treino.'),
        ),
      );
      return;
    }

    setState(() {
      _exerciciosAdicionados.add({
        'nome': nomeExercicio,
        'series': series,
        'repeticoes': repeticoes,
      });

      _exercicioController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exercício adicionado ao treino!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removerExercicio(int index) {
    setState(() {
      _exerciciosAdicionados.removeAt(index);
    });
  }

  Future<void> _cadastrarTreino() async {
    if (!_formKey.currentState!.validate()) return;

    if (_exerciciosAdicionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos um exercício ao treino.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faça login para cadastrar um treino.'),
        ),
      );
      return;
    }

    setState(() => _carregando = true);

    try {
      await FirebaseFirestore.instance.collection('treinos').add({
        'uid': usuario.uid,
        'nome': _nomeController.text.trim(),
        'grupoMuscular': _grupoMuscular!,
        'descricao': _descricaoController.text.trim(),
        'duracaoMinutos': int.parse(_duracaoController.text),
        'exercicios': _exerciciosAdicionados,
        'dataCriacao': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Treino cadastrado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar treino: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ocorreu um erro: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final opcoesExercicios = _grupoMuscular == null
        ? <String>[]
        : _exerciciosPorGrupo[_grupoMuscular] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastrar Treino'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Novo treino',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Preencha as informações e adicione os exercícios do seu treino.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 25),

              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do treino',
                  prefixIcon: Icon(Icons.fitness_center),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o nome do treino.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: _grupoMuscular,
                decoration: const InputDecoration(
                  labelText: 'Grupo muscular',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _gruposMusculares.map((grupo) {
                  return DropdownMenuItem(
                    value: grupo,
                    child: Text(grupo),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _grupoMuscular = valor;
                    _exercicioController.clear();
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Selecione um grupo muscular.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe uma descrição.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _duracaoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duração em minutos',
                  prefixIcon: Icon(Icons.timer),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final duracao = int.tryParse(valor ?? '');

                  if (duracao == null || duracao <= 0) {
                    return 'Informe uma duração válida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              const Divider(),

              const SizedBox(height: 15),

              const Text(
                'Exercícios do treino',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Escolha uma sugestão ou digite o nome de qualquer exercício.',
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 18),

              Autocomplete<String>(
                optionsBuilder: (TextEditingValue texto) {
                  if (_grupoMuscular == null || texto.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }

                  return opcoesExercicios.where(
                    (exercicio) => exercicio.toLowerCase().contains(
                      texto.text.toLowerCase(),
                    ),
                  );
                },
                onSelected: (String exercicio) {
                  _exercicioController.text = exercicio;
                },
                fieldViewBuilder: (
                  context,
                  controller,
                  focusNode,
                  onFieldSubmitted,
                ) {
                  return TextFormField(
                    controller: _exercicioController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Nome do exercício',
                      hintText: _grupoMuscular == null
                          ? 'Selecione primeiro o grupo muscular'
                          : 'Ex.: Supino reto ou exercício personalizado',
                      prefixIcon: const Icon(Icons.fitness_center),
                      border: const OutlineInputBorder(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _seriesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Séries',
                        prefixIcon: Icon(Icons.repeat),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: TextFormField(
                      controller: _repeticoesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Repetições',
                        prefixIcon: Icon(Icons.numbers),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _adicionarExercicio,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar exercício'),
                ),
              ),

              const SizedBox(height: 20),

              if (_exerciciosAdicionados.isNotEmpty) ...[
                Text(
                  'Exercícios adicionados (${_exerciciosAdicionados.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                ..._exerciciosAdicionados.asMap().entries.map((entrada) {
                  final index = entrada.key;
                  final exercicio = entrada.value;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.blue,
                        child: Icon(
                          Icons.fitness_center,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        exercicio['nome'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${exercicio['series']} séries × '
                        '${exercicio['repeticoes']} repetições',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Remover exercício',
                        onPressed: () => _removerExercicio(index),
                      ),
                    ),
                  );
                }),
              ],

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _carregando ? null : _cadastrarTreino,
                  icon: _carregando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _carregando ? 'Salvando...' : 'Cadastrar treino',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
