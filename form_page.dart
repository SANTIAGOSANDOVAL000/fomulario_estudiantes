import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class FormPage extends StatefulWidget {
  final Map<String, dynamic>? estudiante;

  FormPage({this.estudiante});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final supabase = Supabase.instance.client;

  late TextEditingController nombre;
  late TextEditingController email;
  late TextEditingController programa;

  @override
  void initState() {
    super.initState();
    nombre = TextEditingController(text: widget.estudiante?['nombre'] ?? "");
    email = TextEditingController(text: widget.estudiante?['email'] ?? "");
    programa = TextEditingController(text: widget.estudiante?['programa'] ?? "");
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.estudiante != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? "Editar Estudiante" : "Nuevo Estudiante",
          style: GoogleFonts.poppins(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nombre,
              decoration: InputDecoration(labelText: "Nombre"),
            ),
            TextField(
              controller: email,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: programa,
              decoration: InputDecoration(labelText: "Programa"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (isEdit) {
                  // UPDATE
                  await supabase.from('estudiantes').update({
                    'nombre': nombre.text,
                    'email': email.text,
                    'programa': programa.text,
                  }).eq('id', widget.estudiante!['id']);
                } else {
                  // INSERT
                  await supabase.from('estudiantes').insert({
                    'nombre': nombre.text,
                    'email': email.text,
                    'programa': programa.text,
                  });
                }
                Navigator.pop(context);
              },
              child: Text(
                isEdit ? "Guardar Cambios" : "Crear Estudiante",
                style: GoogleFonts.poppins(fontSize: 16),
              ),
            )
          ],
        ),
      ),
    );
  }
}
