page 50120 "M3 Receivables Monitor"
{
    PageType = List;
    SourceTable = Customer;
    Caption = 'Monitorizare creante';
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Customers)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Balance (LCY)"; Rec."Balance (LCY)") { ApplicationArea = All; }
                field("M2 Internal Credit Limit"; Rec."M2 Internal Credit Limit") { ApplicationArea = All; }
                field(M3Overdue; OverdueBalance)
                {
                    ApplicationArea = All;
                    Caption = 'Sold restant';

                    trigger OnDrillDown()
                    var
                        CustLedgerEntry: Record "Cust. Ledger Entry";
                    begin
                        CustLedgerEntry.SetRange("Customer No.", Rec."No.");
                        CustLedgerEntry.SetRange(Open, true);
                        CustLedgerEntry.SetFilter("Due Date", '<%1', WorkDate());
                        Page.Run(Page::"Customer Ledger Entries", CustLedgerEntry);
                    end;
                }
                field("M2 Risk Score"; Rec."M2 Risk Score") { ApplicationArea = All; }
                field("M2 Risk Level"; Rec."M2 Risk Level")
                {
                    ApplicationArea = All;
                    StyleExpr = RiskStyle;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RecalcAll)
            {
                ApplicationArea = All;
                Caption = 'Recalculeaza toti';
                ToolTip = 'Recalculeaza scorul de risc pentru toti clientii.';
                Image = Calculate;

                trigger OnAction()
                var
                    Customer: Record Customer;
                    RiskMgt: Codeunit "M2 Risk Mgt.";
                    CustomerCount: Integer;
                begin
                    if Customer.FindSet() then
                        repeat
                            RiskMgt.UpdateRisk(Customer);
                            CustomerCount += 1;
                        until Customer.Next() = 0;

                    CurrPage.Update(false);
                    Message('Clienti recalculati: %1', CustomerCount);
                end;
            }
        }
        area(Navigation)
        {
            action(OpenCard)
            {
                ApplicationArea = All;
                Caption = 'Fisa client';
                ToolTip = 'Deschide fisa clientului selectat.';
                Image = Customer;
                RunObject = page "Customer Card";
                RunPageLink = "No." = field("No.");
            }
        }
        area(Promoted)
        {
            actionref(RecalcAll_Promoted; RecalcAll) { }
            actionref(OpenCard_Promoted; OpenCard) { }
        }
    }

    trigger OnAfterGetRecord()
    var
        RiskMgt: Codeunit "M2 Risk Mgt.";
    begin
        OverdueBalance := RiskMgt.CalculateOverdueBalance(Rec."No.");

        case Rec."M2 Risk Level" of
            Rec."M2 Risk Level"::High:
                RiskStyle := 'Unfavorable';
            Rec."M2 Risk Level"::Medium:
                RiskStyle := 'Ambiguous';
            Rec."M2 Risk Level"::Low:
                RiskStyle := 'Favorable';
            else
                RiskStyle := 'Standard';
        end;
    end;

    var
        OverdueBalance: Decimal;
        RiskStyle: Text;
}