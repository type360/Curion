const Set<String> picFiles = {
  '-5370815930767709408_120.jpg',
  '-5474170869887208246_120.jpg',
  '-5786183321766704257_121.jpg',
  '-5819875768245792519_121.jpg',
  '-5838318628401515852_119.jpg',
  '-5851326413598821614_121.jpg',
  '-5853563417250172114_119.jpg',
  '-5853810296261553347_121.jpg',
  '-5876234320513970126_120.jpg',
  '-5883342547227184371_121.jpg',
  '-5905543800115890960_121.jpg',
  '-5914668316398564251_121.jpg',
  '-5941458355299749050_121.jpg',
  '-5941878377327735424_121.jpg',
  '-5968662922965748640_121.jpg',
  '-5986865436747828047_119.jpg',
  '-5990972958786128751_121.jpg',
  '-6025003036939324272_121.jpg',
  '-6318711996064403499_121.jpg',
  '3A06E4A887BAB6B44CFD7D048F2BAC8A.jpg',
  '3A9663A83F51C53E9DF0BC710070197B.png',
  '662a-icmpfxc1911932.jpg',
  '7DF7DF682D0F97CCAB17AAA44603BEF0.png',
  'E5F8BB403CF2BE82E6537EA93DA822E0.png',
  'utman1.png',
  'utman2.png',
  'utman3.png',
  'utman4.png',
  'utman5.png',
  'utman6.png',
  'utman7.png',
  'utman8.png',
  'utman9.png',
  'utman10.png',
  'utman11.png',
};

/// 根据远程图片地址寻找 pic 目录中的同名本地资源
String? localPicForUrl(String url) {
  if (url.isEmpty) return null;
  final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
  if (segments.isEmpty) return null;
  final name = segments.last;
  if (!picFiles.contains(name)) return null;
  return 'assets/pic/$name';
}
