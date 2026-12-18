import {
  Body,
  Controller,
  Get,
  Patch,
  Post,
  UploadedFiles,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileFieldsInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { extname, resolve } from 'node:path';
import { mkdirSync } from 'node:fs';
import { BureausService } from './bureaus.service.js';
import { UpdateBureauDto } from './dto/update-bureau.dto.js';
import { ApplyBureauDto } from './dto/apply-bureau.dto.js';
import { AuthGuard } from '../auth/guards/auth.guard.js';
import { RolesGuard } from '../auth/guards/roles.guard.js';
import { Roles } from '../auth/decorators/roles.decorator.js';
import { CurrentUser } from '../auth/decorators/current-user.decorator.js';
import type { JwtPayload } from '../auth/interfaces/jwt-payload.interface.js';
import { UserRole } from '../user/enums/user-role.enum.js';

@Controller('bureaus')
export class BureausController {
  constructor(private readonly bureausService: BureausService) {}

  @Get('me')
  @UseGuards(AuthGuard, RolesGuard)
  @Roles(UserRole.BIRO)
  async getMyProfile(@CurrentUser() user: JwtPayload) {
    return this.bureausService.findMyProfile(user.sub);
  }

  @Patch('me')
  @UseGuards(AuthGuard, RolesGuard)
  @Roles(UserRole.BIRO)
  async updateMyProfile(
    @CurrentUser() user: JwtPayload,
    @Body() updateBureauDto: UpdateBureauDto,
  ) {
    return this.bureausService.saveMyProfile(user.sub, updateBureauDto);
  }

  @Post('apply')
  @UseGuards(AuthGuard, RolesGuard)
  @Roles(UserRole.WISATAWAN, UserRole.BIRO)
  @UseInterceptors(
    FileFieldsInterceptor(
      [
        { name: 'nibDocument', maxCount: 1 },
        { name: 'npwpDocument', maxCount: 1 },
        { name: 'picKtpDocument', maxCount: 1 },
        { name: 'siupDocument', maxCount: 1 },
      ],
      {
        storage: diskStorage({
          destination: (_req, _file, cb) => {
            const dest = resolve(
              process.env.UPLOAD_PRIVATE_DIR ?? './storage/private',
              'docs',
            );
            mkdirSync(dest, { recursive: true });
            cb(null, dest);
          },
          filename: (_req, file, cb) => {
            const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
            cb(
              null,
              `${file.fieldname}-${uniqueSuffix}${extname(file.originalname).toLowerCase()}`,
            );
          },
        }),
        limits: { fileSize: 5 * 1024 * 1024 },
      },
    ),
  )
  async applyBureau(
    @CurrentUser() user: JwtPayload,
    @Body() dto: ApplyBureauDto,
    @UploadedFiles()
    files: {
      nibDocument?: Express.Multer.File[];
      npwpDocument?: Express.Multer.File[];
      picKtpDocument?: Express.Multer.File[];
      siupDocument?: Express.Multer.File[];
    },
  ) {
    return this.bureausService.applyBureau(user.sub, dto, files);
  }
}