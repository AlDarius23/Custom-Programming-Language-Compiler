%{
#include <iostream>
#include <string>
#include <vector>
#include "SymTable.h"

using namespace std;

extern int yylex();
extern int yylineno;
void yyerror(const char *s);

SymTable* globalScope = new SymTable("Global");
SymTable* currentScope = globalScope;

vector<string> currentParams;
bool erori = false;

void enterScope(string name) {
    currentScope = new SymTable(name, currentScope);
}

void exitScope() {
    currentScope = currentScope->getParent();
}

void nr_arg(string nume_functie, int expected, int actual) {
    if (expected != actual) {
        erori = true;
        cerr << "Eroare linia " << yylineno << ": Functia '" << nume_functie 
                  << "' asteapta " << expected << " argumente, dar a primit " << actual << "." << endl;
    }
}
%}

%code requires {
    #include <string>
    #include <vector>
    using namespace std;
}

%union {
    int int_val;
    float float_val;
    string* str_val; 
}
%type <str_val> expr type_ref
%type <int_val> call_args call_args_list

%token CLASS IF ELSE WHILE FOR MAIN PRINT RETURN
%token <int_val> BOOL_VAL INT_VAL
%token <float_val> FLOAT_VAL
%token <str_val> ID STRING_VAL TYPE

%token EQ NEQ LEQ GEQ AND OR

%left OR 
%left AND
%left EQ NEQ
%left '<' '>' LEQ GEQ
%left '+' '-'
%left '*' '/'
%left '.'
%start program

%%

program:
    global main_block
    ;

global:
    global global_declarations
    | 
    ;

global_declarations:
    class_def
    | functions
    | variables
    ;

class_def:
    CLASS ID { enterScope(*$2); } '{' class_body '}' { exitScope(); }
    ;

class_body:
    class_body variables
    | class_body functions
    | 
    ;

functions:
    type_ref ID '(' { currentParams.clear(); enterScope(*$2); } argumente_functii ')' 
    '{' function_body '}' 
    { 
        SymTable* parent = currentScope->getParent();
        if (parent->existsIdStrict(*$2)) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Redefinire functie sau variabila cu numele '" << *$2 << "'." << endl;
        } else {
            parent->addFunc(*$2, *$1, currentParams);
        }
        exitScope(); 
    }
    ;

argumente_functii:
    argumente_functii ',' type_ref ID { 
        if (currentScope->existsIdStrict(*$4)) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Parametru duplicat '" << *$4 << "'." << endl;
        } else {
            currentScope->addVar(*$3, *$4); 
            currentParams.push_back(*$3);
        }
    }
    | type_ref ID { 
        if (currentScope->existsIdStrict(*$2)) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Parametru duplicat '" << *$2 << "'." << endl;
        } else {
            currentScope->addVar(*$1, *$2); 
            currentParams.push_back(*$1);
        }
    }
    | 
    ;

function_body:
    function_body statements
    | function_body variables
    | 
    ;

statements_list:
    statements_list statements
    | 
    ;

statements:
    assignment
    | if_struct
    | while_struct
    | for_struct
    | return_struct
    | print_struct
    | expr ';'          
    ;

if_block: '{' statements_list '}' ;
else_block: '{'  statements_list '}';
while_block: '{' statements_list '}';
for_block: '{' statements_list '}';

if_struct:
    if_header if_block
    | if_header if_block ELSE else_block
    ;

if_header:
    IF '(' expr ')' {
        if (*$3 != "bool") {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Conditia IF trebuie sa fie bool!" << endl;}
    }
    ;


while_struct:
    WHILE '(' expr ')' {
        if (*$3 != "bool") {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Conditia WHILE trebuie sa fie bool!" << endl;}
    } while_block
    ;

for_init:
    assignment 
    ;

for_struct:
    FOR '(' for_init expr ';' finish_expresie ')' for_block
    ;

variables:
    type_ref ID ';' { 
        if (currentScope->existsIdStrict(*$2)) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Redefinire variabila '" << *$2 << "'." << endl;
        } else {
            currentScope->addVar(*$1, *$2); 
        }
    }
    | type_ref ID '=' expr ';' { 
        if (currentScope->existsIdStrict(*$2)) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Redefinire variabila '" << *$2 << "'." << endl;
        } else {
            if (*$1 != *$4) {
                erori = true;
        cerr << "Eroare linia " << yylineno << ": Nu poti initializa " << *$1 << " cu " << *$4 << "!" << endl;
            }
            currentScope->addVar(*$1, *$2); 
        }
    }
    ;

type_ref:
    TYPE      { $$ = $1; }
    | ID      { $$ = $1; } 
    ;

finish_expresie:
    expr '=' expr {
        if (*$1 != "error" && *$3 != "error") {
            if (*$1 != *$3) {
                erori = true;
        cerr << "Eroare linia " << yylineno << ": Mismatch de tip la asignare! In stanga ai " << *$1 << " si in dreapta " << *$3 << endl;
            }
        }
    }
    ;

assignment:
    finish_expresie ';'
    ;

return_struct:
    RETURN expr ';' | RETURN ';' ;

print_struct:
    PRINT '(' expr ')' ';' ;

call_args:
    call_args_list { $$ = $1; }
    | { $$ = 0; }
    ;

call_args_list:
    call_args_list ',' expr { $$ = $1 + 1; }
    | expr { $$ = 1; }
    ;

main_block:
    MAIN '{' { enterScope("main"); } statements_list '}' { exitScope(); }
    ;

expr:
    expr '+' expr { 
        if (*$1 == "error" || *$3 == "error") { $$ = new string("error"); }
        else if (*$1 == *$3) {
             $$ = new string(*$1); 
        } else {
             erori = true;
        cerr << "Eroare linia " << yylineno << ": Operanzi de tipuri diferite (" << *$1 << " si " << *$3 << ") la adunare!" << endl;
             $$ = new string("error");
        }
    }
    | expr '-' expr { 
        if (*$1 == "error" || *$3 == "error") { $$ = new string("error"); }
        else if (*$1 == *$3) {
             $$ = new string(*$1);
        } else {
             erori = true;
        cerr << "Eroare linia " << yylineno << ": Operanzi de tipuri diferite la scadere!" << endl;
             $$ = new string("error");
        }
    }
    | expr '*' expr { 
        if (*$1 == *$3) $$ = new string(*$1);
        else { erori = true;
        cerr << "Eroare linia " << yylineno << ": Tipuri diferite la inmultire!" << endl; $$ = new string("error"); }
    }
    | expr '/' expr { 
        if (*$1 == *$3) $$ = new string(*$1);
        else { erori = true;
        cerr << "Eroare linia " << yylineno << ": Tipuri diferite la impartire!" << endl; $$ = new string("error"); }
    }
    | expr EQ expr  { 
        if (*$1 != *$3){ erori = true;
        cerr << "Eroare linia " << yylineno << ": Comparatie intre tipuri diferite!" << endl;}
        $$ = new string("bool"); 
    }
    | expr NEQ expr { 
        if (*$1 != *$3) {erori = true;
        cerr << "Eroare linia " << yylineno << ": Comparatie intre tipuri diferite!" << endl;}
        $$ = new string("bool"); 
    }
    | expr LEQ expr { $$ = new string("bool"); }
    | expr GEQ expr { $$ = new string("bool"); }
    | expr AND expr { 
        if (*$1 == "bool" && *$3 == "bool") $$ = new string("bool");
        else { erori = true;
        cerr << "Eroare linia " << yylineno << ": && doar pentru bool" << endl; $$ = new string("error"); }
    }
    | expr OR expr { 
        if (*$1 == "bool" && *$3 == "bool") $$ = new string("bool");
        else { erori = true;
        cerr << "Eroare linia " << yylineno << ": || doar pentru bool" << endl; $$ = new string("error"); }
    }
    | expr '<' expr { $$ = new string("bool"); }
    | expr '>' expr { $$ = new string("bool"); }
    | '(' expr ')'  { $$ = $2; }
    | ID {
        if (!currentScope->existsId(*$1)) {
            erori = true;
        cerr << "Eroare la linia " << yylineno << ": Variabila " << *$1 << " nedefinita." << endl;
            $$ = new string("error");
        } else {
            $$ = new string(currentScope->findType(*$1));
        }
    }
    | ID '.' ID {
        string nume_var = *$1; 
        string clasa_var = *$3;
        string nume_clasa = currentScope->findType(nume_var);
        SymTable* clasa = SymTable::getTableByName(nume_clasa);
        if (clasa == NULL) {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": " << nume_var << " nu este un obiect de clasa." << endl;
            $$ = new string("error");
        } else {
            if (!clasa->getIds().count(clasa_var)) {
                erori = true;
        cerr << "Eroare linia " << yylineno << ": Membrul " << clasa_var << " nu exista in clasa " << nume_clasa << endl;
                $$ = new string("error");
            } else {
                $$ = new string(clasa->findType(clasa_var));
            }
        }
    }
    | ID '.' ID '(' call_args ')' {
        string nume_var = *$1;
        string nume_functie = *$3;
        int contor_parametrii = $5;
        string nume_clasa = currentScope->findType(nume_var);
        SymTable* clasa = SymTable::getTableByName(nume_clasa);
        if (clasa && clasa->getIds().count(nume_functie)) {
            IdInfo& info = clasa->getIds()[nume_functie];
            if (info.isFunc) {
                nr_arg(nume_functie, info.params.size(), contor_parametrii);
                $$ = new string(info.type);
            } else {
                erori = true;
        cerr << "Eroare linia " << yylineno << ": " << nume_functie << " nu e metoda." << endl;
                $$ = new string("error");
            }
        } else {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": Metoda sau obiect inexistent." << endl;
            $$ = new string("error");
        }
    }
    | ID '(' call_args ')' {
        string nume_functie = *$1;
        int contor_parametrii = $3;
        SymTable* temp = currentScope;
        IdInfo* info = NULL;
        while(temp) {
            if(temp->getIds().count(nume_functie)) {
                info = &temp->getIds()[nume_functie];
                break;
            }
            temp = temp->getParent();
        }
        if (info && info->isFunc) {
            nr_arg(nume_functie, info->params.size(), contor_parametrii);
            $$ = new string(info->type);
        } else {
            erori = true;
        cerr << "Eroare linia " << yylineno << ": " << nume_functie << " nu este functie." << endl;
            $$ = new string("error");
        }
    }
    | INT_VAL { $$ = new string("int"); }
    | FLOAT_VAL { $$ = new string("float"); }
    | STRING_VAL { $$ = new string("string"); }
    | BOOL_VAL { $$ = new string("bool"); }
    ;

%%

void yyerror(const char *s) {
    erori = true;
        cerr << "Eroare la linia " << yylineno << ": " << s << endl;
}

int main(){
    int result = yyparse();
    if (result == 0 && !erori) {
        cout << "Program corect!" << endl;
        printAllTables("tables.txt");
    }
    return result;
}