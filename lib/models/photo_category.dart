enum PhotoCategory {
  torii("鳥居", "⛩", "神社の入口を象徴する門"),
  komainu("狛犬", "🦁", "神社を守護する一対の像"),
  haiden("拝殿", "🏯", "参拝者がお参りする建物"),
  honden("本殿", "🛕", "御祭神を祀る最も神聖な建物"),
  sessha("摂末社", "⛩", "境内にある小さな神社"),
  temizusha("手水舎", "💧", "参拝前に手と口を清める場所"),
  shimboku("ご神木", "🌲", "神聖な木として信仰される樹木"),
  goshuin("御朱印", "📕", "参拝の証として授与される印"),
  other("その他", "📷", "その神社ならではの見どころ");

  final String label;
  final String emoji;
  final String description;
  const PhotoCategory(this.label, this.emoji, this.description);
}
