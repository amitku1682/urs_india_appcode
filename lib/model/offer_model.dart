class OfferModel{
  String id;
  String title;
  String image;
  String description;
  String status;
  String subCategoryId;
  String subCategoryName;

  // ignore: non_constant_identifier_names
  String updated_at;

  OfferModel(this.id, this.title, this.subCategoryId, this.subCategoryName,
      this.image, this.description, this.status, this.updated_at);
}