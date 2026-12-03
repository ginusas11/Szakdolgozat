class AppFlowState {
  String selectedSeason;
  List<String> childOrder;

  AppFlowState({
    this.selectedSeason = 'Tavasz',
    List<String>? childOrder,
  }) : childOrder = childOrder ?? ['Napirend', 'Játékok', 'Szobák'];
}