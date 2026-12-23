enum PartyKind {
  customer,
  supplier;

  bool get isCustomer => this == PartyKind.customer;
}
