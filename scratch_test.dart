
import "dart:convert";
import "dart:io";

void main() async {
  final client = HttpClient();
  final req = await client.getUrl(Uri.parse("https://api.webapp.prod.blv.foodcase-services.com/BLV_WebApp_WS/webresources/BLV-api/food/351939?lang=de"));
  final res = await req.close();
  final body = await res.transform(utf8.decoder).join();
  final data = jsonDecode(body);
  for (var v in data["values"]) {
    print(v["component"]["name"] + " = " + v["value"].toString());
  }
}
