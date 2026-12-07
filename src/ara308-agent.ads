--  O agente: interpreta pedidos em português e resolve com o motor
--  de teoria dos números (Ara308.NumberTheory).

with Ada.Containers.Vectors;
with Ada.Strings.Unbounded;

package Ara308.Agent is

   use Ada.Strings.Unbounded;

   package Step_Vectors is new Ada.Containers.Vectors
     (Index_Type => Positive, Element_Type => Unbounded_String);

   type Result is record
      Operation  : Unbounded_String;
      Prompt     : Unbounded_String;
      Expression : Unbounded_String;
      Answer     : Unbounded_String;
      Latex      : Unbounded_String;
      Steps      : Step_Vectors.Vector;
   end record;

   function Solve (Prompt : String) return Result;
   --  Levanta Constraint_Error com mensagem em português quando o
   --  pedido não pode ser interpretado ou resolvido.

   function Format_Int (Value : Long_Long_Integer) return String;
   function Render (R : Result) return String;

end Ara308.Agent;
