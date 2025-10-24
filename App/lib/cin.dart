import 'dart:convert';
import 'dart:io';

void fetchData() async {
  final String apiKey = '626a8d932fmsha3053d21ec1f47bp128d8djsn053a421c811f';
  final String host = 'film-chase1.p.rapidapi.com';
  final String path = '/films?items=20&page=1';

  try {
    HttpClient httpClient = HttpClient();
    HttpClientRequest request = await httpClient.getUrl(Uri.https(host, path));
    request.headers.set('X-RapidAPI-Key', apiKey);
    request.headers.set('X-RapidAPI-Host', host);

    HttpClientResponse response = await request.close();

    if (response.statusCode == 200) {
      // Data fetched successfully
      String responseBody = await response.transform(utf8.decoder).join();
      final jsonData = json.decode(responseBody);
      // Process your data here
      print(jsonData);
    } else {
      // Error occurred
      print('Failed to fetch data: ${response.statusCode}');
      // Optionally, you can also print the response body for more information
      // String errorBody = await response.transform(utf8.decoder).join();
      // print('Response body: $errorBody');
    }

    httpClient.close();
  } catch (e) {
    // Exception occurred
    print('Error during HTTP request: $e');
  }
}
