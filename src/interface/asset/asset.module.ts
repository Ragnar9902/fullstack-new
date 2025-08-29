import { Module } from "@nestjs/common";
import { AssetService } from "../../application/asset.service";
import { PrismaService } from "../../infrastructure/prisma.service";
import { AssetController } from "./asset.controller";

@Module({
  controllers: [AssetController],
  providers: [AssetService, PrismaService],
})
export class AssetModule {}
