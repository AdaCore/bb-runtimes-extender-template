with System.Machine_Code;

procedure Ada.Exceptions.Last_Chance_Handler
  (Msg : System.Address; Line : Integer)
is
   pragma Unreferenced (Msg, Line);
begin
   System.Machine_Code.Asm ("cpsid i", Volatile => True);
   loop
      null;
   end loop;
end Ada.Exceptions.Last_Chance_Handler;
