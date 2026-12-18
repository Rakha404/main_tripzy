import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, type EntityManager, Repository } from 'typeorm';
import { Bureau } from './entities/bureau.entity.js';
import { BureauDocument } from './entities/bureau-document.entity.js';
import { UpdateBureauDto } from './dto/update-bureau.dto.js';
import { ApplyBureauDto } from './dto/apply-bureau.dto.js';
import { VerificationStatus } from './enums/verification-status.enum.js';
import { DocumentType } from './enums/document-type.enum.js';
import { User } from '../user/entities/user.entity.js';
import { UserRole } from '../user/enums/user-role.enum.js';

const REQUIRED_ON_CREATE = ['companyName', 'companyPhone'] as const;

export interface InitialBureauProfile {
  userId: string;
  companyName: string;
  companyPhone: string;
}

@Injectable()
export class BureausService {
  constructor(
    @InjectRepository(Bureau)
    private readonly bureauRepository: Repository<Bureau>,
    private readonly dataSource: DataSource,
  ) {}

  async createInitialProfile(
    data: InitialBureauProfile,
    manager?: EntityManager,
  ): Promise<Bureau> {
    const repo = manager ? manager.getRepository(Bureau) : this.bureauRepository;

    return await repo.save(
      repo.create({ ...data, verificationStatus: VerificationStatus.UNVERIFIED }),
    );
  }

  async findMyProfile(userId: string) {
    const bureau = await this.bureauRepository.findOneBy({ userId });

    if (!bureau) {
      return {
        profileComplete: false,
        verificationStatus: VerificationStatus.UNVERIFIED,
      };
    }

    return { profileComplete: !!bureau.address && !!bureau.city, ...bureau };
  }

  async saveMyProfile(
    userId: string,
    updateBureauDto: UpdateBureauDto,
  ): Promise<Bureau> {
    const existing = await this.bureauRepository.findOneBy({ userId });

    if (existing) {
      const updated = this.bureauRepository.merge(existing, updateBureauDto);
      return await this.bureauRepository.save(updated);
    }

    const missing = REQUIRED_ON_CREATE.filter((field) => !updateBureauDto[field]);
    if (missing.length > 0) {
      throw new BadRequestException(
        `Lengkapi data perusahaan terlebih dahulu: ${missing.join(', ')}`,
      );
    }

    const newBureau = this.bureauRepository.create({
      ...updateBureauDto,
      userId,
      verificationStatus: VerificationStatus.UNVERIFIED,
    });

    return await this.bureauRepository.save(newBureau);
  }

  async findByUserId(userId: string): Promise<Bureau | null> {
    return await this.bureauRepository.findOneBy({ userId });
  }

  async applyBureau(
    userId: string,
    dto: ApplyBureauDto,
    files: {
      nibDocument?: Express.Multer.File[];
      npwpDocument?: Express.Multer.File[];
      picKtpDocument?: Express.Multer.File[];
      siupDocument?: Express.Multer.File[];
    },
  ): Promise<Bureau> {
    const nibFile = files?.nibDocument?.[0];
    const npwpFile = files?.npwpDocument?.[0];
    const ktpFile = files?.picKtpDocument?.[0];
    const siupFile = files?.siupDocument?.[0];

    if (!nibFile || !npwpFile || !ktpFile || !siupFile) {
      throw new BadRequestException(
        'Keempat dokumen wajib diunggah: NIB, NPWP, KTP Penanggung Jawab, dan SIUP.',
      );
    }

    return await this.dataSource.transaction(async (manager) => {
      const userRepo = manager.getRepository(User);
      const bureauRepo = manager.getRepository(Bureau);
      const docRepo = manager.getRepository(BureauDocument);

      const user = await userRepo.findOne({ where: { id: userId } });
      if (!user) {
        throw new NotFoundException('User tidak ditemukan');
      }

      let bureau = await bureauRepo.findOne({ where: { userId } });

      if (bureau?.verificationStatus === VerificationStatus.VERIFIED) {
        throw new BadRequestException(
          'Akun Anda sudah terdaftar sebagai Biro terverifikasi.',
        );
      }

      if (bureau?.verificationStatus === VerificationStatus.PENDING) {
        throw new BadRequestException(
          'Pengajuan Anda sedang dalam proses verifikasi Admin.',
        );
      }

      const bureauPayload: Partial<Bureau> = {
        userId,
        companyName: dto.companyName,
        companyPhone: dto.companyPhone,
        address: dto.address,
        city: dto.city,
        description: dto.description ?? null,
        verificationStatus: VerificationStatus.PENDING,
        verificationNote: null,
      };

      if (bureau) {
        bureau = bureauRepo.merge(bureau, bureauPayload);
      } else {
        bureau = bureauRepo.create(bureauPayload);
      }

      const savedBureau = await bureauRepo.save(bureau);

      const docsToSave: Array<{ docType: DocumentType; file: Express.Multer.File }> = [
        { docType: DocumentType.NIB, file: nibFile },
        { docType: DocumentType.NPWP, file: npwpFile },
        { docType: DocumentType.KTP_PJ, file: ktpFile },
        { docType: DocumentType.SIUP, file: siupFile },
      ];

      for (const item of docsToSave) {
        let doc = await docRepo.findOne({
          where: { bureauId: savedBureau.id, docType: item.docType },
        });

       if (doc) {
          doc.filePath = `/private/docs/${item.file.filename}`;
        } else {
          doc = docRepo.create({
            bureauId: savedBureau.id,
            docType: item.docType,
            filePath: `/private/docs/${item.file.filename}`,
          });
        }
        await docRepo.save(doc);
      }

      if (user.role === UserRole.WISATAWAN) {
        user.role = UserRole.BIRO;
        await userRepo.save(user);
      }

      return savedBureau;
    });
  }
}