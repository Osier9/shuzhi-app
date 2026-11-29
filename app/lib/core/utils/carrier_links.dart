/// 运营商营业厅官网。“其他”没有固定入口，返回 null 由界面提示。
const Map<String, String> carrierHallUrls = <String, String>{
  '中国移动': 'https://www.10086.cn',
  '中国联通': 'https://www.10010.com',
  '中国电信': 'https://www.189.cn',
};

String? carrierHallUrl(String carrier) => carrierHallUrls[carrier];
