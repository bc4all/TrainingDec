codeunit 50100 "WS Transport Order Mgt."
{
    // REFACTOR 1: ReleaseOrder does everything in one procedure:
    // header checks, line checks, weight calculation, business rules,
    // freight, delivery date, status change, logging and the user message.
    // Split it into smaller procedures with one responsibility each.
    procedure ReleaseOrder(var TransportOrder: Record "WS Transport Order")
    var
        Customer: Record Customer;
        Item: Record Item;
        TransportOrderLine: Record "WS Transport Order Line";
        TransportLogEntry: Record "WS Transport Log Entry";
        FreightCalculation: Codeunit "WS Freight Calculation";
        TotalWeight: Decimal;
        HasDangerousGoods: Boolean;
        LineCount: Integer;
    begin
        if TransportOrder.Status <> TransportOrder.Status::Open then
            Error('Order %1 must be open to be released.', TransportOrder."No.");
        if TransportOrder."Customer No." = '' then
            Error('Customer No. must be filled in on order %1.', TransportOrder."No.");
        if not Customer.Get(TransportOrder."Customer No.") then
            Error('Customer %1 does not exist.', TransportOrder."Customer No.");
        if Customer.Blocked <> Customer.Blocked::" " then
            Error('Customer %1 is blocked.', Customer."No.");
        if TransportOrder."Order Date" = 0D then
            TransportOrder."Order Date" := WorkDate();
        if TransportOrder."Distance (km)" <= 0 then
            Error('Distance must be greater than zero on order %1.', TransportOrder."No.");

        TransportOrderLine.SetRange("Order No.", TransportOrder."No.");
        if TransportOrderLine.FindSet(true) then
            repeat
                LineCount += 1;
                if TransportOrderLine.Quantity <= 0 then
                    Error('Quantity must be positive on line %1.', TransportOrderLine."Line No.");
                if not Item.Get(TransportOrderLine."Item No.") then
                    Error('Item %1 does not exist.', TransportOrderLine."Item No.");
                if Item.Blocked then
                    Error('Item %1 is blocked.', Item."No.");
                if TransportOrderLine."Unit Weight (kg)" = 0 then
                    TransportOrderLine."Unit Weight (kg)" := Item."Gross Weight";
                TransportOrderLine."Line Weight (kg)" := Round(TransportOrderLine.Quantity * TransportOrderLine."Unit Weight (kg)", 0.01);
                TransportOrderLine.Modify();
                TotalWeight += TransportOrderLine."Line Weight (kg)";
                if TransportOrderLine.Dangerous then
                    HasDangerousGoods := true;
            until TransportOrderLine.Next() = 0;

        if LineCount = 0 then
            Error('Order %1 has no lines.', TransportOrder."No.");
        if HasDangerousGoods and (TransportOrder."Transport Type" <> TransportOrder."Transport Type"::ADR) then
            Error('Order %1 contains dangerous goods and must use transport type ADR.', TransportOrder."No.");
        if (TransportOrder."Transport Type" = TransportOrder."Transport Type"::Pallet) and (TotalWeight > 24000) then
            Error('Pallet transport is limited to 24000 kg. Order %1 weighs %2 kg.', TransportOrder."No.", TotalWeight);

        TransportOrder."Total Weight (kg)" := TotalWeight;
        TransportOrder."Freight Amount" := FreightCalculation.CalcFreightAmount(TransportOrder);
        TransportOrder."Planned Delivery Date" :=
            CalcDate(StrSubstNo('<+%1D>', FreightCalculation.GetDeliveryDays(TransportOrder."Transport Type")), TransportOrder."Order Date");
        TransportOrder.Status := TransportOrder.Status::Released;
        TransportOrder.Modify(true);

        TransportLogEntry.Init();
        TransportLogEntry."Order No." := TransportOrder."No.";
        TransportLogEntry.Description :=
            CopyStr(StrSubstNo('Released. Weight %1 kg, freight %2.', TotalWeight, TransportOrder."Freight Amount"), 1, MaxStrLen(TransportLogEntry.Description));
        TransportLogEntry."Created At" := CurrentDateTime();
        TransportLogEntry."User ID" := CopyStr(UserId(), 1, MaxStrLen(TransportLogEntry."User ID"));
        TransportLogEntry.Insert(true);

        if GuiAllowed() then
            Message('Order %1 released. Freight amount: %2.', TransportOrder."No.", TransportOrder."Freight Amount");
    end;

    procedure ReopenOrder(var TransportOrder: Record "WS Transport Order")
    begin
        if TransportOrder.Status = TransportOrder.Status::Shipped then
            Error('Order %1 is already shipped.', TransportOrder."No.");
        TransportOrder.Status := TransportOrder.Status::Open;
        TransportOrder.Modify(true);
    end;

    // REFACTOR 4: old entry point kept for callers that only know the order number.
    // New code should call ReleaseOrder. Mark this one as obsolete.
    procedure Release(OrderNo: Code[20])
    var
        TransportOrder: Record "WS Transport Order";
    begin
        TransportOrder.Get(OrderNo);
        ReleaseOrder(TransportOrder);
    end;
}
