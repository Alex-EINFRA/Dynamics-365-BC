tableextension 50110 "M2 Customer" extends Customer
{
    fields
    {
        field(50110; "M2 Internal Credit Limit"; Decimal)
        {
            Caption = 'Limita interna de credit';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(50111; "M2 Risk Score"; Integer)
        {
            Caption = 'Scor de risc';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50112; "M2 Risk Level"; Enum "M2 Risk Level")
        {
            Caption = 'Nivel de risc';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}

pageextension 50103 "M2 Customer Card" extends "Customer Card"
{
    layout
    {
        addlast(General)
        {
            field("M2 Internal Credit Limit"; Rec."M2 Internal Credit Limit")
            {
                ApplicationArea = All;
                ToolTip = 'Limita de credit stabilita intern, in lei.';

                trigger OnValidate()
                begin
                    CalculateAmounts();
                end;
            }
            field(M2Available; Available)
            {
                ApplicationArea = All;
                Caption = 'Disponibil din limita';
                ToolTip = 'Limita interna minus soldul clientului.';
                Editable = false;
            }
            field(M2Overdue; OverdueBalance)
            {
                ApplicationArea = All;
                Caption = 'Sold restant';
                ToolTip = 'Suma ramasa in lei din inregistrarile cu scadenta depasita la data de lucru.';
                Editable = false;
            }
            field("M2 Risk Score"; Rec."M2 Risk Score")
            {
                ApplicationArea = All;
                ToolTip = 'Scorul de risc calculat pe baza soldului restant, a limitei interne si a parametrilor de risc.';
                Editable = false;
            }
            field("M2 Risk Level"; Rec."M2 Risk Level")
            {
                ApplicationArea = All;
                ToolTip = 'Nivelul de risc calculat pe baza scorului de risc si a parametrilor de risc.';
                Editable = false;
            }

        }

    }
    actions
    {
        addlast(processing)
        {
            action(M2UpdateRisk)
            {
                ApplicationArea = All;
                Caption = 'Recalculeaza riscul';
                Image = Calculate;

                trigger OnAction()
                var
                    RiskMgt: Codeunit "M2 Risk Mgt.";
                begin
                    RiskMgt.UpdateRisk(Rec);
                end;
            }
        }
        addlast(Promoted)
        {
            actionref(M2UpdateRisk_Promoted; M2UpdateRisk) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CalculateAmounts();
    end;

    var
        Available: Decimal;
        OverdueBalance: Decimal;

    local procedure CalculateAmounts()
    var
        RiskMgt: Codeunit "M2 Risk Mgt.";
    begin
        Rec.CalcFields("Balance (LCY)");
        Available := Rec."M2 Internal Credit Limit" - Rec."Balance (LCY)";
        OverdueBalance := RiskMgt.CalculateOverdueBalance(Rec."No.");
    end;
}
