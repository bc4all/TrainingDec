codeunit 50103 "WS Freight Calculation"
{
    // REFACTOR 2: two case statements switch on the same enum.
    // Every new transport type means editing both of them.
    // Replace them with an interface implemented by the enum values.
    procedure CalcFreightAmount(TransportOrder: Record "WS Transport Order"): Decimal
    var
        TransportSetup: Record "WS Transport Setup";
        Amount: Decimal;
        Pallets: Integer;
    begin
        TransportSetup.Get();
        case TransportOrder."Transport Type" of
            TransportOrder."Transport Type"::Standard:
                Amount := TransportOrder."Distance (km)" * TransportSetup."Base Rate per km";
            TransportOrder."Transport Type"::Express:
                begin
                    Amount := TransportOrder."Distance (km)" * TransportSetup."Base Rate per km";
                    Amount += Amount * TransportSetup."Express Surcharge %" / 100;
                end;
            TransportOrder."Transport Type"::Pallet:
                begin
                    Pallets := Round(TransportOrder."Total Weight (kg)" / 500, 1, '>');
                    if Pallets = 0 then
                        Pallets := 1;
                    Amount := Pallets * TransportSetup."Pallet Rate";
                end;
            TransportOrder."Transport Type"::ADR:
                Amount := TransportOrder."Distance (km)" * TransportSetup."Base Rate per km" + TransportSetup."ADR Fee";
        end;
        exit(Round(Amount, 0.01));
    end;

    procedure GetDeliveryDays(TransportType: Enum "WS Transport Type"): Integer
    begin
        case TransportType of
            TransportType::Standard:
                exit(3);
            TransportType::Express:
                exit(1);
            TransportType::Pallet:
                exit(5);
            TransportType::ADR:
                exit(4);
        end;
    end;
}
