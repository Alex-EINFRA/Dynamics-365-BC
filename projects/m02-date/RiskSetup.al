enum 50112 "M2 Risk Level"
{
    Extensible = true;

    value(0; " ") { Caption = ' '; }
    value(1; Low) { Caption = 'Scazut'; }
    value(2; Medium) { Caption = 'Mediu'; }
    value(3; High) { Caption = 'Ridicat'; }
}

table 50111 "M2 Risk Setup"
{
    Caption = 'Setari risc client';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { Caption = 'Cheie'; }
        field(2; "Usage Warning %"; Decimal) { Caption = 'Utilizare limita - atentie %'; InitValue = 80; }
        field(3; "Usage High %"; Decimal) { Caption = 'Utilizare limita - ridicat %'; InitValue = 100; }
        field(4; "Overdue High %"; Decimal) { Caption = 'Pondere restanta - ridicat %'; InitValue = 30; }
        field(5; "Medium Score"; Integer) { Caption = 'Scor minim risc mediu'; InitValue = 25; }
        field(6; "High Score"; Integer) { Caption = 'Scor minim risc ridicat'; InitValue = 75; }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}

page 50113 "M2 Risk Setup"
{
    PageType = Card;
    SourceTable = "M2 Risk Setup";
    Caption = 'Setari risc client';
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Usage Warning %"; Rec."Usage Warning %") { ApplicationArea = All; }
                field("Usage High %"; Rec."Usage High %") { ApplicationArea = All; }
                field("Overdue High %"; Rec."Overdue High %") { ApplicationArea = All; }
                field("Medium Score"; Rec."Medium Score") { ApplicationArea = All; }
                field("High Score"; Rec."High Score") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}