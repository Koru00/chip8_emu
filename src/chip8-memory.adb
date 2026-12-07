with Ada.Directories;
with Ada.Streams;
with Ada.Streams.Stream_IO;
with Interfaces;  use Interfaces;
with Chip8.Types; use Chip8.Types;

package body Chip8.Memory is
   Fontset_Data : constant Byte_Array (0 .. 79) :=
     (16#F0#,
      16#90#,
      16#90#,
      16#90#,
      16#F0#, -- 0
      16#20#,
      16#60#,
      16#20#,
      16#20#,
      16#70#, -- 1
      16#F0#,
      16#10#,
      16#F0#,
      16#80#,
      16#F0#, -- 2
      16#F0#,
      16#10#,
      16#F0#,
      16#10#,
      16#F0#, -- 3
      16#90#,
      16#90#,
      16#F0#,
      16#10#,
      16#10#, -- 4
      16#F0#,
      16#80#,
      16#F0#,
      16#10#,
      16#F0#, -- 5
      16#F0#,
      16#80#,
      16#F0#,
      16#90#,
      16#F0#, -- 6
      16#F0#,
      16#10#,
      16#20#,
      16#40#,
      16#40#, -- 7
      16#F0#,
      16#90#,
      16#F0#,
      16#90#,
      16#F0#, -- 8
      16#F0#,
      16#90#,
      16#F0#,
      16#10#,
      16#F0#, -- 9
      16#F0#,
      16#90#,
      16#F0#,
      16#90#,
      16#90#, -- A
      16#E0#,
      16#90#,
      16#E0#,
      16#90#,
      16#E0#, -- B
      16#F0#,
      16#80#,
      16#80#,
      16#80#,
      16#F0#, -- C
      16#E0#,
      16#90#,
      16#90#,
      16#90#,
      16#E0#, -- D
      16#F0#,
      16#80#,
      16#F0#,
      16#80#,
      16#F0#, -- E
      16#F0#,
      16#80#,
      16#F0#,
      16#80#,
      16#80# -- F
     );

   procedure Initialize (Mem : out Memory_Type) is
   begin
      Mem.RAM := (others => 0);

      -- Copy fontset in ram
      for I in Fontset_Data'Range loop
         Mem.RAM (Fontset_Start_Address + Address (I)) := Fontset_Data (I);
      end loop;
   end Initialize;

   function Read_Byte (Mem : Memory_Type; Addr : Address) return Byte is
   begin
      return Mem.RAM (Addr);
   end Read_Byte;

   procedure Write_Byte
     (Mem : in out Memory_Type; Addr : Address; Value : Byte) is
   begin
      Mem.RAM (Addr) := Value;
   end Write_Byte;

   function Read_Word (Mem : Memory_Type; Addr : Address) return Word is
      MSB : Word;
      LSB : Word;
   begin
      MSB := Word (Mem.RAM (Addr));
      MSB := Word (Interfaces.Shift_Left (Interfaces.Unsigned_16 (MSB), 8));
      LSB := Word (Mem.RAM (Addr + 1));

      return MSB or LSB;
   end Read_Word;

   procedure Load_ROM (Mem : in out Memory_Type; File_Path : String) is
      package SIO renames Ada.Streams.Stream_IO;

      File   : SIO.File_Type;
      Stream : SIO.Stream_Access;

      Current_Addr : Natural := 0;
      Buffer_Byte : Byte := 0;
   begin
      if not Ada.Directories.Exists (File_Path) then
         raise ROM_Not_Found_Error;
      end if;

      SIO.Open (File => File, Mode => SIO.In_File, Name => File_Path);
      Stream := SIO.Stream (File);

      while not SIO.End_Of_File (File) loop
         if (Current_Addr > Natural (Address'Last)) then
            SIO.Close (File);
            raise ROM_Too_Large_Error;
         end if;
   
         Byte'Read(Stream, Buffer_Byte);
         Mem.RAM (Address (Current_Addr) + Program_Start_Address) := Buffer_Byte;
         Current_Addr := Current_Addr + 1;
      end loop;

      SIO.Close (File);
   end Load_ROM;

end Chip8.Memory;
