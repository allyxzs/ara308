--  Interface web local do ARA 308 (GNAT.Sockets, biblioteca padrão).
--  GET / serve a página; POST /api/solve resolve o pedido em JSON.

package Ara308.Web is

   procedure Serve (Port : Positive := 3080);

end Ara308.Web;
