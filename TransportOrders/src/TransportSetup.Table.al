table 50102 "WS Transport Setup"
{
    Caption = 'Transport Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Base Rate per km"; Decimal)
        {
            Caption = 'Base Rate per km';
            MinValue = 0;
        }
        field(3; "Express Surcharge %"; Decimal)
        {
            Caption = 'Express Surcharge %';
            MinValue = 0;
        }
        field(4; "Pallet Rate"; Decimal)
        {
            Caption = 'Pallet Rate';
            MinValue = 0;
        }
        field(5; "ADR Fee"; Decimal)
        {
            Caption = 'ADR Fee';
            MinValue = 0;
        }
        field(10; "Carrier API URL"; Text[250])
        {
            Caption = 'Carrier API URL';
            ExtendedDatatype = URL;
        }
        // REFACTOR 5: the API key is stored as plain text in a setup table.
        // Anyone with read access to this table can see it.
        field(11; "Carrier API Key"; Text[250])
        {
            Caption = 'Carrier API Key';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
