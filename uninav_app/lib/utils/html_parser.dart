/// Strips HTML tags from Google Directions `html_instructions`.
String stripHtmlTags(String html) {
  return html.replaceAll(RegExp(r'<[^>]*>'), '');
}
