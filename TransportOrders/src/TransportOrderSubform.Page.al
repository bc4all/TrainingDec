page 50102 "WS Transport Order Subform"
{
    Caption = 'Lines';
    PageType = ListPart;
    SourceTable = "WS Transport Order Line";
    ApplicationArea = All;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.")
                {
                }
                field(Description; Rec.Description)
                {
                }
                field(Quantity; Rec.Quantity)
                {
                }
                field("Unit Weight (kg)"; Rec."Unit Weight (kg)")
                {
                }
                field("Line Weight (kg)"; Rec."Line Weight (kg)")
                {
                }
                field(Dangerous; Rec.Dangerous)
                {
                }
            }
        }
    }
}
