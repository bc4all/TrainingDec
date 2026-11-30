page 50103 "WS Transport Setup"
{
    Caption = 'Transport Setup';
    PageType = Card;
    SourceTable = "WS Transport Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Rates)
            {
                Caption = 'Rates';

                field("Base Rate per km"; Rec."Base Rate per km")
                {
                }
                field("Express Surcharge %"; Rec."Express Surcharge %")
                {
                }
                field("Pallet Rate"; Rec."Pallet Rate")
                {
                }
                field("ADR Fee"; Rec."ADR Fee")
                {
                }
            }
            group(Carrier)
            {
                Caption = 'Carrier';

                field("Carrier API URL"; Rec."Carrier API URL")
                {
                }
                // REFACTOR 5: the key is shown and stored as plain text.
                field("Carrier API Key"; Rec."Carrier API Key")
                {
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
