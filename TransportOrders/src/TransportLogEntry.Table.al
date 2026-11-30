table 50103 "WS Transport Log Entry"
{
    Caption = 'Transport Log Entry';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Order No."; Code[20])
        {
            Caption = 'Order No.';
            TableRelation = "WS Transport Order";
        }
        field(3; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(4; "Created At"; DateTime)
        {
            Caption = 'Created At';
        }
        field(5; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = EndUserIdentifiableInformation;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Order; "Order No.")
        {
        }
    }
}
