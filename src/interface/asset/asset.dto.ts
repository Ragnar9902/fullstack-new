import {
  IsDateString,
  IsEnum,
  IsNumber,
  IsOptional,
  IsString,
} from 'class-validator';

export class CreateAssetDto {
  @IsString()
  description: string = '';

  @IsDateString()
  acquisitionDate: string = '';

  @IsNumber()
  cost: number = 0;

  @IsNumber()
  currentValue: number = 0;

  @IsEnum(['active', 'disposed', 'transferred'])
  status: string = '';

  @IsNumber()
  companyId: number = 0;

  @IsNumber()
  categoryId: number = 0;
}
export class ReqUser {
  @IsNumber()
  userId: number = 0;
}

export class TransferAssetDto {
  @IsNumber()
  locationId: number = 0;

  @IsNumber()
  employeeId: number = 0;

  @IsNumber()
  areaId: number = 0;
}
export class UpdateAssetDto {
  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  @IsDateString()
  acquisitionDate?: string;

  @IsOptional()
  @IsNumber()
  cost?: number;

  @IsOptional()
  @IsNumber()
  currentValue?: number;

  @IsOptional()
  @IsEnum(['active', 'disposed', 'transferred'])
  status?: string;

  @IsOptional()
  @IsNumber()
  companyId?: number;

  @IsOptional()
  @IsNumber()
  categoryId?: number;
}
