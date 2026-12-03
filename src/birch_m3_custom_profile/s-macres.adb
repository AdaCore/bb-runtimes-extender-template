package body System.Machine_Reset is

   procedure OS_Exit (Status : Integer)
     with No_Return, Export, Convention => C, External_Name => "_exit";

   procedure OS_Abort
     with No_Return, Export, Convention => C, External_Name => "abort";

   procedure OS_Exit (Status : Integer) is
      pragma Unreferenced (Status);
   begin
      raise Program_Error;
   end OS_Exit;

   procedure OS_Abort is
   begin
      raise Program_Error;
   end OS_Abort;

   procedure Stop is
   begin
      raise Program_Error;
   end Stop;

end System.Machine_Reset;
