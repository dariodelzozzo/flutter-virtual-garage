import 'package:material_ui/material_ui.dart';

class VehicleCreatePage extends StatelessWidget {
  const VehicleCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('New Vehicle'),
          leading: CloseButton(),
          actions: <Widget>[
            TextButton(
              onPressed: () {},
              child: Text("SAVE"),
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              Image(image: AssetImage('images/no_img.png')),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Enter vehicle name',
                ),
                // The validator receives the text that the user has entered.
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter some text';
                  }
                  return null;
                },
              ),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Enter vehicle license plate',
                ),
                // The validator receives the text that the user has entered.
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter some text';
                  }
                  return null;
                },
              ),
            ],
          ),
        ));
  }
}
