import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:json_pixabay_pub_app/config.dart';
import 'package:json_pixabay_pub_app/view/detail.dart';
import 'package:json_pixabay_pub_app/service/color_convert.dart';
import 'package:http/http.dart' as http;

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  //  Property
  List data = [];
  String query = '빅데이터';
  TextEditingController queryController = TextEditingController();

  final box = GetStorage();

  //  For publisher
  var version = 0; //  0:한글, 1:영문
  List title = [];

  //  초기 로딩 여부
  bool _isInitLoading = true;

  //----------------------------------------------------------
  ColorConvert colorConvert = ColorConvert();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  //  두 개의 API를 모두 받은 뒤에만 화면을 그리게 하는 초기화 함수 initState with async
  Future<void> _initData() async {
    try {
      await Future.wait([getJSONData(), getTitleData()]);
    } catch (e) {
      debugPrint('init error: $e');
    } finally {
      if (mounted) {
        _isInitLoading = false;
        setState(() {});
      }
    }
  }

  /*
  mounted는 개발자가 선언하는 변수가 아니고
  statefulWidget의 State 클래스가 기본으로 제공하는 Property
  - 화면이 살아 있을 경우 true
  - dispose()가 호출되어 화면이 사라지면 false
  */

  @override
  void dispose() {
    queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //  사용자 OS 언어 확인
    final deviceLocale = Get.deviceLocale;
    final lang = deviceLocale?.languageCode; //  'ko', 'en'
    version = ((lang == 'ko') ? 0 : 1);

    //  초기 로딩 중에는 아예 다른 화면만
    if (_isInitLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: colorConvert.parseColor(title[version]['color']),
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          children: [
            Text(title[version]['title'], style: TextStyle(fontSize: 15),),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 300,
                  child: TextField(
                    controller: queryController,
                    decoration: InputDecoration(
                      hintText: title[version]['hint'],
                      border: UnderlineInputBorder()
                    ),
                    onChanged: (value) {
                      getJSONData();
                      setState(() {});
                    },
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    if (queryController.text.trim().isEmpty) {
                      errorSnackBar();
                    } else {
                      getJSONData();
                      setState(() {});
                    }
                  },
                  icon: Icon(Icons.search, color: Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Center(
        child: data.isEmpty
        ? Text('데이터가 없습니다.')
        : GridView.builder(
                itemCount: data.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 5
                ),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      box.write('searchText', queryController.text.trim());
                      box.write('imageUrl', data[index]['largeImageURL']);
                      Get.to(Detail());
                    },
                    child: Card(
                      child: Image.network(
                        '${data[index]['largeImageURL']}',
                        width: 200,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  //  Function
  void errorSnackBar() {
    Get.snackbar('경고', '검색어를 입력하지 않았습니다');
  }

  Future<void> getJSONData() async {
    var url = Uri.parse(
      'https://pixabay.com/api/?key=53745957-2f1e05feb69f0b7f7cc271e46'
      '&q=${queryController.text.trim()}',
    );
    var response = await http.get(url);
    var dataConvertedJSON = json.decode(utf8.decode(response.bodyBytes));

    List result = dataConvertedJSON['hits'];

    data.clear();
    data.addAll(result);

    //  Get keys in JSON
    final keys = (result.first as Map<String, dynamic>).keys.toList();
    debugPrint('$keys');
    setState(() {});
  }

  Future<void> getTitleData() async {
    var url = Uri.parse('https://zeushahn.github.io/Test/pixabay.json');
    var response = await http.get(url);
    var dataConvertedJSON = json.decode(utf8.decode(response.bodyBytes));

    List results = dataConvertedJSON['results'];

    title.clear();
    title.addAll(results);

    //  Get keys in JSON
    final keys = (results.first as Map<String, dynamic>).keys.toList();
    debugPrint('$keys');
    setState(() {});
  }
}
