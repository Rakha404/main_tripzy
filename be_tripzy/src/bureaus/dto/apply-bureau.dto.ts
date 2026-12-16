import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

export class ApplyBureauDto {
  @IsNotEmpty({ message: 'Nama perusahaan/biro wajib diisi' })
  @IsString()
  @MaxLength(150)
  companyName: string;

  @IsNotEmpty({ message: 'Nomor telepon perusahaan wajib diisi' })
  @IsString()
  @MaxLength(20)
  companyPhone: string;

  @IsNotEmpty({ message: 'Alamat lengkap wajib diisi' })
  @IsString()
  address: string;

  @IsNotEmpty({ message: 'Kota/Kabupaten wajib diisi' })
  @IsString()
  @MaxLength(80)
  city: string;

  @IsOptional()
  @IsString()
  description?: string;
}