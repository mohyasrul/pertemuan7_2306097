import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class Product {
  String name;
  int price;
  String? imagePath;
  String? imageUrl;

  Product({
    required this.name,
    required this.price,
    this.imagePath,
    this.imageUrl,
  });
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Management',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ProductPage(),
    );
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  List<Product> products = [];
  XFile? selectedImage;
  String? imageUrl;

  void addProduct(Product product) {
    setState(() {
      products.add(product);
    });
  }

  void updateProduct(int index, Product product) {
    setState(() {
      products[index] = product;
    });
  }

  void deleteProduct(int index) {
    setState(() {
      products.removeAt(index);
    });
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      selectedImage = image;
    });
  }

  void showForm({Product? product, int? index}) {
    TextEditingController nameController = TextEditingController(
      text: product?.name ?? "",
    );
    TextEditingController priceController = TextEditingController(
      text: product?.price.toString() ?? "",
    );
    TextEditingController urlController = TextEditingController(
      text: product?.imageUrl ?? "",
    );

    // Reset selected image untuk form baru
    selectedImage = null;
    imageUrl = null;
    if (product?.imagePath != null) {
      selectedImage = XFile(product!.imagePath!);
    }
    if (product?.imageUrl != null) {
      imageUrl = product!.imageUrl!;
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            title: Text(index != null ? "Edit Produk" : "Tambah Produk"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: "Nama Produk"),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(labelText: "Harga Produk"),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 15),
                TextField(
                  controller: urlController,
                  decoration: InputDecoration(
                    labelText: "URL Gambar",
                    hintText: "https://example.com/image.jpg",
                  ),
                ),
                SizedBox(height: 10),
                if (urlController.text.isNotEmpty)
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(border: Border.all()),
                    child: Image.network(
                      urlController.text,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(child: Text("URL tidak valid"));
                      },
                    ),
                  ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Nama produk tidak boleh kosong")),
                    );
                    return;
                  }
                  if (priceController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Harga tidak boleh kosong")),
                    );
                    return;
                  }
                  final newProduct = Product(
                    name: nameController.text,
                    price: int.parse(priceController.text),
                    imagePath: selectedImage?.path,
                    imageUrl: urlController.text.isEmpty
                        ? null
                        : urlController.text,
                  );
                  if (index != null) {
                    updateProduct(index, newProduct);
                  } else {
                    addProduct(newProduct);
                  }
                  selectedImage = null;
                  imageUrl = null;
                  Navigator.pop(context);
                },
                child: Text("Simpan"),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Produk"),
        backgroundColor: const Color.fromARGB(255, 9, 224, 17),
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (_, index) {
          return ListTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
              child: products[index].imagePath != null
                  ? Image.file(
                      File(products[index].imagePath!),
                      fit: BoxFit.cover,
                    )
                  : products[index].imageUrl != null
                  ? Image.network(
                      products[index].imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.error),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: Icon(Icons.image),
                    ),
            ),
            title: Text(products[index].name),
            subtitle: Text("Harga: ${products[index].price}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    showForm(product: products[index], index: index);
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => deleteProduct(index),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showForm();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
