with Chip8.Types; use Chip8.Types;

package Chip8.Memory is
   Fontset_Start_Address : constant Address := 16#050#;
   Program_Start_Address : constant Address := 16#200#;

   ROM_Not_Found_Error, ROM_Too_Large_Error : exception;

   type Memory_Type is private;

   procedure Initialize (Mem : out Memory_Type);
   function Read_Byte (Mem : Memory_Type; Addr : Address) return Byte;
   procedure Write_Byte
     (Mem : in out Memory_Type; Addr : Address; Value : Byte);
   function Read_Word (Mem : Memory_Type; Addr : Address) return Word;
   procedure Load_ROM (Mem : in out Memory_Type; File_Path : String);
private
   type RAM_Array is array (Address) of Byte;
   type Memory_Type is record
      RAM : RAM_Array := (others => 0);
   end record;
end Chip8.Memory;
