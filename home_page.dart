import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'form_page.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;

  // Controladores
  final TextEditingController searchController = TextEditingController();
  String searchText = "";
  String sortBy = "nombre";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4E8FF),

      // APPBAR
      appBar: AppBar(
        backgroundColor: Color(0xFF7B2CBF),
        title: Text(
          "Estudiantes",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        elevation: 3,
      ),

      // CUERPO
      body: Column(
        children: [
          SizedBox(height: 10),

          // 🔍 BARRA DE BÚSQUEDA
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Buscar estudiante...",
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.search, color: Color(0xFF7B2CBF)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),

          // 🔽 MENÚ DE ORDEN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.sort, color: Color(0xFF7B2CBF)),
                  SizedBox(width: 8),
                  Text("Ordenar por:"),

                  SizedBox(width: 10),

                  DropdownButton<String>(
                    value: sortBy,
                    underline: SizedBox(),
                    icon: Icon(Icons.arrow_drop_down, color: Color(0xFF7B2CBF)),
                    items: const [
                      DropdownMenuItem(
                        value: "nombre",
                        child: Text("Nombre"),
                      ),
                      DropdownMenuItem(
                        value: "programa",
                        child: Text("Programa"),
                      ),
                      DropdownMenuItem(
                        value: "fecha",
                        child: Text("Fecha de registro"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        sortBy = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 10),

          // 📋 LISTA DE ESTUDIANTES
          Expanded(
            child: FutureBuilder(
              future: supabase.from('estudiantes').select(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData) {
                  return Center(child: Text("No hay estudiantes."));
                }

                final data = snapshot.data as List<dynamic>;

                // 🔎 FILTRO DE BÚSQUEDA
                final filtered = data.where((e) {
                  final nombre = e["nombre"].toString().toLowerCase();
                  final programa = e["programa"].toString().toLowerCase();
                  final email = e["email"].toString().toLowerCase();

                  return nombre.contains(searchText) ||
                      programa.contains(searchText) ||
                      email.contains(searchText);
                }).toList();

                // 🔽 ORDENAMIENTO
                if (sortBy == "nombre") {
                  filtered.sort((a, b) => a["nombre"].compareTo(b["nombre"]));
                } else if (sortBy == "programa") {
                  filtered.sort((a, b) => a["programa"].compareTo(b["programa"]));
                } else if (sortBy == "fecha") {
                  filtered.sort(
                      (a, b) => a["created_at"].compareTo(b["created_at"]));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final e = filtered[index];

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      elevation: 5,
                      shadowColor: Colors.deepPurple.withOpacity(0.3),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(14),

                        title: Text(
                          e['nombre'],
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4A148C),
                          ),
                        ),

                        subtitle: Text(
                          "${e['email']} • ${e['programa']}",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6A1B9A),
                          ),
                        ),

                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () async {
                            await supabase
                                .from('estudiantes')
                                .delete()
                                .eq('id', e['id']);

                            setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ➕ BOTÓN PARA AGREGAR (FAB)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF7B2CBF),
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FormPage()),
          ).then((_) => setState(() {}));
        },
      ),
    );
  }
}
