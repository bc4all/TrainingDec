codeunit 50101 "WS Transport Statistics"
{
    // REFACTOR 3: every procedure here returns the right result and reads far more data than it needs.

    // Sums one field in a loop. CalcSums does it in a single query.
    procedure GetCustomerFreightTotal(CustomerNo: Code[20]): Decimal
    var
        TransportOrder: Record "WS Transport Order";
        Total: Decimal;
    begin
        TransportOrder.SetRange("Customer No.", CustomerNo);
        if TransportOrder.Find('-') then
            repeat
                Total += TransportOrder."Freight Amount";
            until TransportOrder.Next() = 0;
        exit(Total);
    end;

    // Counts all rows to answer a yes or no question.
    procedure CustomerHasOpenOrders(CustomerNo: Code[20]): Boolean
    var
        TransportOrder: Record "WS Transport Order";
    begin
        TransportOrder.SetRange("Customer No.", CustomerNo);
        TransportOrder.SetRange(Status, TransportOrder.Status::Open);
        exit(TransportOrder.Count() > 0);
    end;

    // Loads the full Item record for every line. Only Description is used.
    procedure GetHeaviestItemDescription(OrderNo: Code[20]): Text
    var
        TransportOrderLine: Record "WS Transport Order Line";
        Item: Record Item;
        MaxWeight: Decimal;
        Result: Text;
    begin
        TransportOrderLine.SetRange("Order No.", OrderNo);
        if TransportOrderLine.FindSet() then
            repeat
                if Item.Get(TransportOrderLine."Item No.") then
                    if TransportOrderLine."Line Weight (kg)" > MaxWeight then begin
                        MaxWeight := TransportOrderLine."Line Weight (kg)";
                        Result := Item.Description;
                    end;
            until TransportOrderLine.Next() = 0;
        exit(Result);
    end;

    // Nested loops: all customers times all orders. A query or a filtered Count would do.
    procedure GetOrdersPerCustomer(): Text
    var
        Customer: Record Customer;
        TransportOrder: Record "WS Transport Order";
        Summary: TextBuilder;
        Counter: Integer;
    begin
        if Customer.FindSet() then
            repeat
                Counter := 0;
                TransportOrder.Reset();
                if TransportOrder.FindSet() then
                    repeat
                        if TransportOrder."Customer No." = Customer."No." then
                            Counter += 1;
                    until TransportOrder.Next() = 0;
                if Counter > 0 then
                    Summary.AppendLine(StrSubstNo('%1: %2', Customer.Name, Counter));
            until Customer.Next() = 0;
        exit(Summary.ToText());
    end;
}
