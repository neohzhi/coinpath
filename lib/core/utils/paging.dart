/// Index to show after the list of pages changed (e.g. an account was deleted).
int clampPage(int index, int pageCount) {
  if (pageCount <= 0) return 0;
  return index < 0 ? 0 : (index >= pageCount ? pageCount - 1 : index);
}
