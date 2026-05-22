%{
#include <iostream>
#include <string>
#include "limbaj.tab.h" 
%}

%option noyywrap
%option yylineno

%%

"int"|"float"|"bool"|"string"|"void" { yylval.str_val = new std::string(yytext); return TYPE; }

"class"     return CLASS;
"if"        return IF;
"else"      return ELSE;
"while"     return WHILE;
"for"       return FOR;
"main"      return MAIN;
"print"     return PRINT;
"return"    return RETURN;

"true"|"false"      return BOOL_VAL;

[-]?[0-9]+              { yylval.int_val = atoi(yytext); return INT_VAL; }
[-]?[0-9]+\.[0-9]+      { yylval.float_val = atof(yytext); return FLOAT_VAL; }

\"[^\"]*\"          { yylval.str_val = new std::string(yytext); return STRING_VAL; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.str_val = new std::string(yytext); return ID; }

"=="        return EQ;
"!="        return NEQ;
"<="        return LEQ;
">="        return GEQ;
"&&"        return AND;
"||"        return OR;

"//".* { }

[ \t\n]+    ; 
.           { return yytext[0]; }

%%