--  Interface de linha de comando do ARA 308.

package Ara308.CLI is

   procedure Run (Arguments : String);

   --  Pergunta única quando Arguments não é vazio; modo conversa
   --  quando é vazio. "--serve" e "--port N" sobem a interface web.

end Ara308.CLI;
