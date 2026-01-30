import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flare_flutter/flare_actor.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diabetes Prediction',
      theme: ThemeData(
        primaryColor: Color(0xFFD2B48C),
        scaffoldBackgroundColor: Color(0xFFF5DEB3),
        textTheme: TextTheme(
          bodyText1: TextStyle(color: Colors.black87),
          bodyText2: TextStyle(color: Colors.black87),
          headline6: TextStyle(color: Colors.black87),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => HomePage(),
        '/input': (context) => InputPage(),
        '/result': (context) => ResultPage(),
        '/information': (context) => InformationPage(),
        '/awareness': (context) => AwarenessPage(),
        '/educational_resources': (context) => EducationalResourcesPage(),
        '/faq': (context) => FAQPage(),
        '/support': (context) => SupportPage(),
      },
    );
  }
}


class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TYPE 2 DIABETES PREDICTOR'),
      ),

      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/information');
                },
                child: Text('Information'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/awareness');
                },
                child: Text('Awareness'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/input');
                },
                child: Text('Predict Diabetes'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/faq');
                },
                child: Text('FAQs'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/support');
                },
                child: Text('Support'),
              ),
              SizedBox(height:20),
              FlareActor(
                'assets/your_animation_file.flr',
                animation:'idle',
                fit:BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InputPage extends StatefulWidget {
  @override
  _InputPageState createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  TextEditingController glucoseController = TextEditingController();
  TextEditingController insulinController = TextEditingController();
  TextEditingController skinThicknessController = TextEditingController();
  TextEditingController bloodPressureController = TextEditingController();
  TextEditingController bmiController = TextEditingController();
  TextEditingController ageController = TextEditingController();

  Future<String> predictDiabetes() async {
    final url = 'http://127.0.0.1:5000/predict';
    final data = {
      'glucose': glucoseController.text,
      'insulin': insulinController.text,
      'skin_thickness': skinThicknessController.text,
      'blood_pressure': bloodPressureController.text,
      'bmi': bmiController.text,
      'age': ageController.text,
    };

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['predictionResult'];
    } else {
      throw Exception('Failed to predict: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Input'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: glucoseController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Glucose',
              ),
            ),
            TextField(
              controller: insulinController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Insulin',
              ),
            ),
            TextField(
              controller: skinThicknessController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Skin Thickness',
              ),
            ),
            TextField(
              controller: bloodPressureController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Blood Pressure',
              ),
            ),
            TextField(
              controller: bmiController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'BMI',
              ),
            ),
            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Age',
              ),
            ),
            SizedBox(height: 20), // Add spacing between fields
            ElevatedButton(
              onPressed: () {
                predictDiabetes().then((predictionResult) {
                  Navigator.pushNamed(context, '/result',
                      arguments: {'predictionResult': predictionResult});
                }).catchError((error) {
                  print(error);
                });
              },
              child: Text('Predict'),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> inputData =
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    String predictionResult = inputData['predictionResult'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Result'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Prediction Result: $predictionResult',
              style: TextStyle(fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }
}

class InformationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Information'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type 2 Diabetes (T2D)',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Type 2 diabetes (T2D) is a chronic condition that affects the way your body metabolizes sugar (glucose). With type 2 diabetes, your body either resists the effects of insulin — a hormone that regulates the movement of sugar into your cells — or doesn\'t produce enough insulin to maintain normal glucose levels.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              'Risk factors for developing type 2 diabetes include:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '- Being overweight or obese',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Having a family history of diabetes',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Having prediabetes',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Being physically inactive',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Having high blood pressure',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Having low levels of high-density lipoprotein (HDL)',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class AwarenessPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Awareness'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preventing Type 2 Diabetes (T2D)',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Regular physical activity is one of the most effective ways to prevent or manage type 2 diabetes. Aim for at least 150 minutes of moderate-intensity aerobic activity, such as brisk walking, cycling, or swimming, each week. Additionally, include strength training exercises at least two days a week.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              'Other lifestyle changes that can help prevent type 2 diabetes include:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '- Eating a healthy, balanced diet that is rich in fruits, vegetables, whole grains, and lean proteins',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Maintaining a healthy weight',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Limiting consumption of sugary drinks and processed foods',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Getting enough quality sleep',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              '- Managing stress levels through relaxation techniques or mindfulness practices',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class FAQPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FAQs'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Q: What are the risk factors for Type 2 Diabetes?',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'A: The risk factors include being overweight or obese, having a family history of diabetes, having prediabetes, being physically inactive, having high blood pressure, and having low levels of high-density lipoprotein (HDL).',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              'Q: How can I prevent Type 2 Diabetes?',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'A: Preventive measures include regular physical activity, maintaining a healthy diet, limiting sugary drinks and processed foods, getting enough quality sleep, and managing stress levels.',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class SupportPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Support'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Support Center',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'For any assistance or queries, please reach out to our support team:',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              'Email: hemapriyahkm@gmail.com',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'Phone: 123-456-7890',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
class EducationalResourcesPage extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
      
  }
}

