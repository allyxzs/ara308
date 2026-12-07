with Ada.Exceptions;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara308.Agent;
with Ara308.Web;

package body Ara308.CLI is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;

   Banner : constant String :=
     ASCII.LF &
     "    ___    ____  ___       ____   ___   ___" & ASCII.LF &
     "   /   |  / __ \/   |     |___ \ / _ \ ( _ )" & ASCII.LF &
     "  / /| | / /_/ / /| |      __) | | | |/ _ \" & ASCII.LF &
     " / ___ |/ _, _/ ___ |     / __/ | |_| | (_) |" & ASCII.LF &
     "/_/  |_/_/ |_/_/  |_|    |_____|\___/ \___/" & ASCII.LF &
     "        teoria dos números em Ada" & ASCII.LF;

   Examples : constant array (Positive range <>) of Unbounded_String :=
     (To_Unbounded_String ("primo 97"),
      To_Unbounded_String ("primos ate 100"),
      To_Unbounded_String ("mdc de 48 e 180"),
      To_Unbounded_String ("inverso de 3 mod 11"),
      To_Unbounded_String ("totiente de 36"),
      To_Unbounded_String ("fatorar 360"),
      To_Unbounded_String ("rsa com p 61 e q 53 cifrar 42"),
      To_Unbounded_String ("quantos primos ate 100"));

   procedure Answer (Prompt : String) is
      R : constant Agent.Result := Agent.Solve (Prompt);
   begin
      Put_Line (Agent.Render (R));
   exception
      when E : Constraint_Error =>
         Put_Line (Standard_Error,
                   "Não consegui resolver isso: "
                   & Ada.Exceptions.Exception_Message (E));
   end Answer;

   procedure Run (Arguments : String) is
   begin
      if Arguments = "--serve" or else
        (Arguments'Length > 8
         and then Arguments (Arguments'First .. Arguments'First + 7) = "--serve ")
      then
         Ara308.Web.Serve (Port => 3080);
         return;
      end if;

      if Arguments /= "" then
         Answer (Arguments);
         return;
      end if;

      Put_Line (Banner);
      Put_Line ("Exemplos:");
      for Example of Examples loop
         Put_Line ("  • " & To_String (Example));
      end loop;
      Put_Line (ASCII.LF & "Digite 'sair' para encerrar." & ASCII.LF);
      loop
         Put ("ARA 308 › ");
         declare
            Line : constant String := Get_Line;
         begin
            exit when Line = "sair" or Line = "exit" or Line = "quit";
            if Line /= "" then
               Answer (Line);
               New_Line;
            end if;
         end;
      end loop;
   exception
      when End_Error =>
         null;
   end Run;

end Ara308.CLI;
