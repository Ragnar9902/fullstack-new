import { NotFoundException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { PrismaService } from '../infrastructure/prisma.service';
import { CreateAssetDto, TransferAssetDto } from '../interface/asset/asset.dto';
import { AssetService } from './asset.service';

describe('AssetService', () => {
  let service: AssetService;
  let prismaService: PrismaService;

  const mockPrismaService = {
    asset: {
      findMany: jest.fn(),
      findUnique: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      delete: jest.fn(),
    },
    assetAssignment: {
      findFirst: jest.fn(), // Added mock for findFirst
      create: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AssetService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<AssetService>(AssetService);
    prismaService = module.get<PrismaService>(PrismaService);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('findAll', () => {
    it('should return an array of assets', async () => {
      const assets = [
        {
          id: 1,
          description: 'Laptop',
          companyId: 1,
          categoryId: 1,
          status: 'active',
        },
      ];
      mockPrismaService.asset.findMany.mockResolvedValue(assets);

      const result = await service.listWithFilters({});

      expect(prismaService.asset.findMany).toHaveBeenCalled();
      expect(result).toEqual(assets);
    });
  });

  describe('create', () => {
    it('should create and return an asset', async () => {
      const dto: CreateAssetDto = {
        currentValue: 33,
        cost: 33.02,
        acquisitionDate: '',
        description: 'Laptop',
        companyId: 1,
        categoryId: 1,
        status: 'active',
      };
      const createdAsset = { id: 1, ...dto };
      mockPrismaService.asset.create.mockResolvedValue(createdAsset);

      const result = await service.create(dto);

      expect(prismaService.asset.create).toHaveBeenCalledWith({
        data: {
          description: dto.description,
          acquisitionDate: dto.acquisitionDate,
          cost: dto.cost,
          currentValue: dto.currentValue,
          status: dto.status,
          companyId: dto.companyId,
          categoryId: dto.categoryId,
        },
      });
      expect(result).toEqual(createdAsset);
    });
  });

  describe('transfer', () => {
    it('should transfer an asset and create an assignment', async () => {
      const assetId = 1;
      const dto: TransferAssetDto = { employeeId: 1, areaId: 1, locationId: 1 };
      const asset = {
        id: assetId,
        description: 'Laptop',
        companyId: 1,
        categoryId: 1,
      };
      const assignment = {
        id: 1,
        assetId,
        ...dto,
        startDate: new Date(),
        endDate: null,
      };

      mockPrismaService.asset.findUnique.mockResolvedValue(asset);
      mockPrismaService.assetAssignment.findFirst.mockResolvedValue(null); // No existing assignment
      mockPrismaService.assetAssignment.create.mockResolvedValue(assignment);

      const result = await service.transfer(assetId, dto);

      expect(prismaService.asset.findUnique).toHaveBeenCalledWith({
        where: { id: assetId },
      });
      expect(prismaService.assetAssignment.findFirst).toHaveBeenCalledWith({
        where: { assetId: assetId, endDate: null },
      });
      expect(prismaService.assetAssignment.create).toHaveBeenCalledWith({
        data: {
          assetId,
          employeeId: dto.employeeId,
          areaId: dto.areaId,
          locationId: dto.locationId,
          startDate: expect.any(Date),
        },
      });
      expect(result).toEqual(assignment);
    });

    it('should throw NotFoundException if asset does not exist', async () => {
      const assetId = 999;
      const dto: TransferAssetDto = { employeeId: 1, areaId: 1, locationId: 1 };

      mockPrismaService.asset.findUnique.mockResolvedValue(null);

      await expect(service.transfer(assetId, dto)).rejects.toThrow(
        NotFoundException,
      );
      expect(prismaService.asset.findUnique).toHaveBeenCalledWith({
        where: { id: assetId },
      });
      expect(prismaService.assetAssignment.findFirst).not.toHaveBeenCalled(); // Should not reach findFirst
    });
  });
});
