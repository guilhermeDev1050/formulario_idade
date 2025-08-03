import 'package:flutter/material.dart';

void main() {
  runApp(
    MaterialApp(home: FormularioPage(), debugShowCheckedModeBanner: false),
  );
}

class FormularioPage extends StatefulWidget {
  @override
  _FormularioPageState createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  DateTime? _dataNascimento;
  String? _sexoSelecionado;

  void _selecionarData(BuildContext context) async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (dataEscolhida != null) {
      setState(() {
        _dataNascimento = dataEscolhida;
      });
    }
  }

  bool _ehMaiorDeIdade(DateTime nascimento) {
    final hoje = DateTime.now();
    final idade = hoje.year - nascimento.year;
    if (hoje.month < nascimento.month ||
        (hoje.month == nascimento.month && hoje.day < nascimento.day)) {
      return idade - 1 >= 18;
    }
    return idade >= 18;
  }

  void _enviarFormulario() {
    if (_formKey.currentState!.validate()) {
      if (_dataNascimento == null) {
        _mostrarMensagem('Selecione uma data de nascimento.');
        return;
      }

      if (!_ehMaiorDeIdade(_dataNascimento!)) {
        _mostrarMensagem('Você precisa ter 18 anos ou mais.');
        return;
      }

      if (_sexoSelecionado == null) {
        _mostrarMensagem('Selecione o sexo.');
        return;
      }

      _mostrarMensagem('Formulário enviado com sucesso!');
    }
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Formulário')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(labelText: 'Nome Completo'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe o nome completo.';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    _dataNascimento == null
                        ? 'Data de Nascimento: não selecionada'
                        : 'Data: ${_dataNascimento!.day}/${_dataNascimento!.month}/${_dataNascimento!.year}',
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () => _selecionarData(context),
                    child: Text('Selecionar Data'),
                  ),
                ],
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _sexoSelecionado,
                decoration: InputDecoration(labelText: 'Sexo'),
                items: ['Homem', 'Mulher']
                    .map(
                      (sexo) =>
                          DropdownMenuItem(value: sexo, child: Text(sexo)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _sexoSelecionado = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Selecione o sexo.' : null,
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _enviarFormulario,
                child: Text('Enviar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
