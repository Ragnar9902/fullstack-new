import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { PrismaService } from './infrastructure/prisma.service';
import { AssetModule } from './interface/asset/asset.module';
import { AuthModule } from './interface/auth/auth.module';

@Module({
  imports: [
    AssetModule,
    AuthModule,
    JwtModule.register({
      secret: process.env.JWT_SECRET || 'secretKey',
      signOptions: { expiresIn: '60m' },
    }),
  ],
  providers: [PrismaService],
})
export class AppModule {}
