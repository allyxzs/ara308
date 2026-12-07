--  ARA 308 — agente especializado em teoria dos números.
--  Pacote raiz: tipos comuns a todo o projeto.

with Ada.Containers.Vectors;

package Ara308 is

   Version : constant String := "0.1.0";
   Author  : constant String := "allyxzs";
   Name    : constant String := "ARA 308";

   --  Inteiros de 64 bits com sinal: toda a matemática do projeto usa
   --  Long_Long_Integer. Valores fora do intervalo geram
   --  Constraint_Error, nunca um resultado silenciosamente errado.

   package Prime_Vectors is new Ada.Containers.Vectors
     (Index_Type => Positive, Element_Type => Long_Long_Integer);

   type Factor is record
      Prime    : Long_Long_Integer := 0;
      Exponent : Long_Long_Integer := 0;
   end record;

   package Factor_Vectors is new Ada.Containers.Vectors
     (Index_Type => Positive, Element_Type => Factor);

   type Bezout_Result is record
      GCD : Long_Long_Integer := 0;
      X   : Long_Long_Integer := 0;
      Y   : Long_Long_Integer := 0;
   end record;

   type Congruence_Result is record
      Has_Solution : Boolean := False;
      Solution     : Long_Long_Integer := 0;
      Modulus      : Long_Long_Integer := 0;
   end record;

   type CRT_Result is record
      Has_Solution : Boolean := False;
      Solution     : Long_Long_Integer := 0;
      Modulus      : Long_Long_Integer := 0;
   end record;

   type RSA_Key is record
      N : Long_Long_Integer := 0;
      E : Long_Long_Integer := 0;
      D : Long_Long_Integer := 0;
   end record;

end Ara308;
