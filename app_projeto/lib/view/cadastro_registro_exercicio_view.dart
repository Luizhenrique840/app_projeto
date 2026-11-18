
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroRegistroExercicioView extends StatefulWidget {
  final String nomeExercicio;

  const CadastroRegistroExercicioView({
    super.key,
    required this.nomeExercicio,
  });

  @override
  State<CadastroRegistroExercicioView> createState() =>
      _CadastroRegistroExercicioViewState();
}

class _CadastroRegistroExercicioViewState
    extends State<CadastroRegistroExercicioView> {

  final _formKey = GlobalKey<FormState>();

  final _seriesController = TextEditingController();
  final _repeticoesController = TextEditingController();
  final _cargaController = TextEditingController();

  bool _carregando = false;

  @override
  void dispose() {
    _seriesController.dispose();
    _repeticoesController.dispose();
    _cargaController.dispose();
    super.dispose();
  }

  Future<void> _salvarRegistro() async {
    if (!_formKey.currentState!.validate()) return;

    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Faça login para registrar um exercício.'),
        ),
      );
      return;
    }

    setState(() => _carregando = true);

    try {
      final carga = double.parse(
        _cargaController.text.trim().replaceAll(',', '.'),
      );

      await FirebaseFirestore.instance
          .collection('registros_exercicios')
          .add({
        'uid': usuario.uid,
        'nomeExercicio': widget.nomeExercicio,
        'series': int.parse(_seriesController.text),
        'repeticoes': int.parse(_repeticoesController.text),
        'carga': carga,
        'dataRegistro': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro salvo com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);

    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar: ${e.message}'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar exercício'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.fitness_center,
                size: 50,
                color: Colors.blue,
              ),

              const SizedBox(height: 15),

              const Text(
                'Registrar desempenho',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Exercício: ${widget.nomeExercicio}',
                style: const TextStyle(
                  fontSize: 17,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              TextFormField(
                controller: _seriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade de séries',
                  prefixIcon: Icon(Icons.repeat),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final numero = int.tryParse(valor ?? '');

                  if (numero == null || numero <= 0) {
                    return 'Informe uma quantidade válida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _repeticoesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Repetições por série',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final numero = int.tryParse(valor ?? '');

                  if (numero == null || numero <= 0) {
                    return 'Informe uma quantidade válida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _cargaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Carga utilizada (kg)',
                  prefixIcon: Icon(Icons.monitor_weight),
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final numero = double.tryParse(
                    (valor ?? '').trim().replaceAll(',', '.'),
                  );

                  if (numero == null || numero < 0) {
                    return 'Informe uma carga válida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _carregando ? null : _salvarRegistro,
                  icon: _carregando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _carregando
                        ? 'Salvando...'
                        : 'Salvar registro',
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
