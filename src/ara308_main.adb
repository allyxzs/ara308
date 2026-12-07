--  Ponto de entrada do ARA 308.
--  Uso: ara308 "media de 2, 4, 6, 8" | ara308 | ara308 --serve

with Ada.Command_Line;
with Ada.Strings.Unbounded;
with Ara308.CLI;

procedure Ara308_Main is
   use Ada.Command_Line;
   Arguments : Ada.Strings.Unbounded.Unbounded_String;
begin
   for I in 1 .. Argument_Count loop
      if I > 1 then
         Ada.Strings.Unbounded.Append (Arguments, " ");
      end if;
      Ada.Strings.Unbounded.Append (Arguments, Argument (I));
   end loop;
   Ara308.CLI.Run (Ada.Strings.Unbounded.To_String (Arguments));
end Ara308_Main;
