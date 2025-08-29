import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Put,
  Query,
  UseGuards,
} from '@nestjs/common';
import { AssetService } from '../../application/asset.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CreateAssetDto, UpdateAssetDto } from './asset.dto';

@Controller('assets')
@UseGuards(JwtAuthGuard)
export class AssetController {
  constructor(private assetService: AssetService) {}

  // CRUD
  @Post()
  @UseGuards(JwtAuthGuard)
  async create(@Body() createAssetDto: CreateAssetDto) {
    return this.assetService.create(createAssetDto);
  }

  @Get()
  async list(@Query() filters: any) {
    return this.assetService.listWithFilters(filters);
  }

  @Get(':id')
  async get(@Param('id') id: number) {
    return this.assetService.getById(id);
  }

  @Put(':id')
  async update(@Param('id') id: string, @Body() dto: UpdateAssetDto) {
    const assetId = parseInt(id, 10);
    return this.assetService.update(assetId, dto);
  }

  @Delete(':id')
  async delete(@Param('id') id: number) {
    return this.assetService.delete(id);
  }

  // Operaciones especiales
  @Put(':id/dispose')
  async dispose(@Param('id') id: string) {
    const assetId = parseInt(id, 10);
    return this.assetService.dispose(assetId);
  }

  @Post(':id/transfer')
  @UseGuards(JwtAuthGuard)
  async transfer(
    @Param('id') id: string,
    @Body() body: { employeeId: number; areaId: number; locationId: number },
  ) {
    const assetId = parseInt(id, 10);
    return this.assetService.transfer(assetId, body);
  }

  // Consultas
  @Get('recent-by-category')
  async recentByCategory() {
    return this.assetService.recentByCategory();
  }

  @Get('custodians-by-area')
  async custodiansByArea() {
    return this.assetService.custodiansByArea();
  }

  @Get('total-value-by-area')
  async totalValueByArea() {
    return this.assetService.totalValueByArea();
  }

  @Get('last-creation-date')
  async lastCreationDate() {
    return this.assetService.lastCreationDate();
  }

  @Get('inventory-by-type')
  async inventoryByType() {
    return this.assetService.inventoryByType();
  }
}
