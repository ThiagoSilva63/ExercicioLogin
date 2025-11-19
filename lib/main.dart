import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AplicacaoShield());
}

class AplicacaoShield extends StatelessWidget {
  const AplicacaoShield({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHIELD - Acesso',
      debugShowCheckedModeBanner: false,
      home: const TelaLogin(),
    );
  }
}

class Agente {
  final String id;
  final String senha;
  final String nome;
  final String foto;
  final String mensagem;

  Agente({
    required this.id,
    required this.senha,
    required this.nome,
    required this.foto,
    required this.mensagem,
  });

  factory Agente.fromJson(Map<String, dynamic> json) {
    return Agente(
      id: json['id'] as String,
      senha: json['senha'] as String,
      nome: json['nome'] as String,
      foto: json['foto'] as String,
      mensagem: json['mensagem'] as String,
    );
  }
}

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginEstado();
}

class _TelaLoginEstado extends State<TelaLogin> {
  final controladorId = TextEditingController();
  final controladorSenha = TextEditingController();

  List<Agente> listaAgentes = [];
  bool carregando = true;
  String erroCarregamento = "";

  @override
  void initState() {
    super.initState();
    carregarAgentes();
  }

  Future<void> carregarAgentes() async {
    try {
      final dados = await rootBundle.loadString('assets/dados/agentes.json');
      final jsonConvertido = json.decode(dados) as List<dynamic>;
      listaAgentes = jsonConvertido
          .map((e) => Agente.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      erroCarregamento = "Erro ao carregar dados: $e";
    } finally {
      setState(() {
        carregando = false;
      });
    }
  }

  Agente? autenticar(String id, String senha) {
    try {
      return listaAgentes.firstWhere(
          (a) => a.id == id.trim() && a.senha == senha,
      );
    } catch (e) {
      return null;
    }
  }

  void aoClicarEntrar() {
    final resultado = autenticar(controladorId.text, controladorSenha.text);
    if (resultado != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TelaConfirmacao(agente: resultado),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Identificação ou senha incorretas'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A1A2F),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (erroCarregamento.isNotEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A1A2F),
        body: Center(
          child: Text(
            erroCarregamento,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A1A2F),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 380,
          decoration: BoxDecoration(
            color: const Color(0xFF11233F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueGrey, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/shield.png',
                width: 120,
              ),
              const SizedBox(height: 16),
              const Text(
                'S.H.I.E.L.D. — Acessar Sistema',
                style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controladorId,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Identificação',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controladorSenha,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Senha',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: aoClicarEntrar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A1A2F),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                ),
                child: const Text(
                  'Entrar',
                  style: TextStyle(fontSize: 16, color:Colors.white)
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Agentes disponíveis: ${listaAgentes.map((a) => a.id).join(', ')}',
                style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TelaConfirmacao extends StatelessWidget {
  final Agente agente;

  const TelaConfirmacao({super.key, required this.agente});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1A2F),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          width: 380,
          decoration: BoxDecoration(
            color: const Color(0xFF11233F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueGrey, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.asset(
                  agente.foto,
                  width: 140,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                agente.nome,
                style: const TextStyle(
                    fontSize: 22,
                    color: Colors.lightBlueAccent,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                agente.mensagem,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A1A2F),
                ),
                child: const Text('Voltar',style: TextStyle(fontSize: 16, color:Colors.white),
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}