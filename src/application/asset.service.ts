import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../infrastructure/prisma.service';
import {
  CreateAssetDto,
  TransferAssetDto,
  UpdateAssetDto,
} from '../interface/asset/asset.dto';

@Injectable()
export class AssetService {
  constructor(private prisma: PrismaService) {}

  async create(dto: CreateAssetDto) {
    // Create the asset first to get its ID
    const asset = await this.prisma.asset.create({
      data: {
        description: dto.description,
        acquisitionDate: new Date(dto.acquisitionDate || new Date()),
        cost: dto.cost,
        currentValue: dto.currentValue,
        status: dto.status || 'active',
        companyId: dto.companyId,
        categoryId: dto.categoryId,
      },
    });

    // Create the asset history record
    await this.prisma.assetHistory.create({
      data: {
        assetId: asset.id,
        userId: 1,
        eventType: 'CREATED',
        details: 'Activo creado',
      },
    });

    return asset;
  }

  // async create(dto: CreateAssetDto) {
  //   return this.prisma.asset.create({ data: dto });
  // }

  async listWithFilters(filters: any) {
    // Implementa filtros dinámicos y ordenamiento basado en consulta 1
    const where = { companyId: 1 };
    if (filters.companyId) where.companyId = Number(filters.companyId);
    // ... agregar otros filtros similares
    return this.prisma.asset.findMany({
      where,
      include: {
        company: true,
        category: true,
        assignments: { where: { endDate: null } },
      },
      orderBy: filters.sort
        ? { [filters.sort.split('_')[0]]: filters.sort.split('_')[1] }
        : { id: 'asc' },
    });
  }

  async getById(id: number) {
    return this.prisma.asset.findUnique({
      where: { id },
      include: { assignments: true, history: true },
    });
  }

  async transfer(
    id: number,
    { employeeId, areaId, locationId }: TransferAssetDto,
  ) {
    const asset = await this.prisma.asset.findUnique({ where: { id } });
    if (!asset) {
      throw new NotFoundException(`Asset with ID ${id} not found`);
    }

    const currentAssignment = await this.prisma.assetAssignment.findFirst({
      where: { assetId: id, endDate: null },
    });
    if (currentAssignment) {
      await this.prisma.assetAssignment.update({
        where: { id: currentAssignment.id },
        data: { endDate: new Date() },
      });
    }

    await this.prisma.assetHistory.create({
      data: {
        assetId: asset.id,
        userId: 1,
        eventType: 'TRASLADO',
        details: 'Traslado desde asignación',
      },
    });

    return this.prisma.assetAssignment.create({
      data: {
        assetId: id,
        employeeId,
        areaId,
        locationId,
        startDate: new Date(),
      },
    });
  }
  async update(id: number, dto: UpdateAssetDto) {
    return this.prisma.asset.update({
      where: { id },
      data: {
        ...dto, // Para actualizar todos los campos del DTO
        acquisitionDate: new Date(dto.acquisitionDate || ''), // Convertir a objeto Date
      },
    });
    // Trigger en DB maneja history y update_date
  }

  async delete(id: number) {
    return this.prisma.asset.delete({ where: { id } });
  }

  async dispose(id: number) {
    return this.prisma.asset.update({
      where: { id },
      data: { status: 'disposed' },
    });
    // Trigger maneja history
  }

  // async transfer(
  //   id: number,
  //   {
  //     employeeId,
  //     areaId,
  //     locationId,
  //   }: { employeeId: number; areaId: number; locationId: number }
  // ) {
  //   const currentAssignment = await this.prisma.assetAssignment.findFirst({
  //     where: { assetId: id, endDate: null },
  //   });
  //   if (currentAssignment) {
  //     await this.prisma.assetAssignment.update({
  //       where: { id: currentAssignment.id },
  //       data: { endDate: new Date() },
  //     });
  //   }
  //   return this.prisma.assetAssignment.create({
  //     data: {
  //       assetId: id,
  //       employeeId,
  //       areaId,
  //       locationId,
  //       startDate: new Date(),
  //     },
  //   });
  //   // Trigger maneja history
  // }

  async recentByCategory() {
    // Basado en consulta 2
    const oneMonthAgo = new Date();
    oneMonthAgo.setMonth(oneMonthAgo.getMonth() - 1);
    return this.prisma.asset.groupBy({
      by: ['categoryId'],
      where: { acquisitionDate: { gte: oneMonthAgo } },
      _count: true,
      _sum: { cost: true },
    });
  }

  async custodiansByArea() {
    // Basado en consulta 3
    return this.prisma.area.findMany({
      include: {
        assignments: {
          where: { endDate: null },
          include: { employee: true },
        },
      },
    });
  }

  async totalValueByArea() {
    // Basado en consulta 4
    return this.prisma.area.groupBy({
      by: ['id'],
      _sum: {
        // Necesita join, usar raw query o aggregate
        // Para simplicidad, usar Prisma raw
      },
    });
    // Implementar con $queryRaw para sum(currentValue) via join
  }

  async lastCreationDate() {
    // Basado en consulta 5
    const max = await this.prisma.asset.aggregate({
      _max: { acquisitionDate: true },
    });
    return max._max.acquisitionDate;
  }

  async inventoryByType() {
    // Basado en consulta 6
    return this.prisma.asset.groupBy({
      by: ['categoryId'],
      where: { status: 'active' },
      _count: true,
    });
  }
}
