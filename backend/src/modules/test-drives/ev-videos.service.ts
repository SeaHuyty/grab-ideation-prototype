import { Injectable, NotFoundException } from '@nestjs/common';
import { isRecordNotFound } from '../../common/utils/prisma-errors.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import type { EvVideo } from '../../generated/prisma/client.js';
import type { CreateEvVideoDto } from './dto/create-ev-video.dto.js';
import type { UpdateEvVideoDto } from './dto/update-ev-video.dto.js';

const toVideo = (row: EvVideo) => ({
  id: row.id,
  title: { en: row.titleEn, km: row.titleKm },
  source: { en: row.sourceEn, km: row.sourceKm },
  duration: row.duration,
  thumbnailUrl: row.thumbnailUrl,
  videoUrl: row.videoUrl,
});

@Injectable()
export class EvVideosService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const rows = await this.prisma.evVideo.findMany({
      orderBy: [{ createdAt: 'desc' }, { id: 'asc' }],
    });
    return rows.map(toVideo);
  }

  async create({ title, source, ...fields }: CreateEvVideoDto) {
    const row = await this.prisma.evVideo.create({
      data: {
        ...fields,
        titleEn: title.en,
        titleKm: title.km,
        sourceEn: source.en,
        sourceKm: source.km,
      },
    });
    return toVideo(row);
  }

  async update(id: string, { title, source, ...fields }: UpdateEvVideoDto) {
    const row = await this.orNotFound(
      this.prisma.evVideo.update({
        where: { id },
        data: {
          ...fields,
          titleEn: title?.en,
          titleKm: title?.km,
          sourceEn: source?.en,
          sourceKm: source?.km,
        },
      }),
    );
    return toVideo(row);
  }

  async remove(id: string) {
    await this.orNotFound(this.prisma.evVideo.delete({ where: { id } }));
  }

  private async orNotFound(write: Promise<EvVideo>) {
    try {
      return await write;
    } catch (error) {
      if (isRecordNotFound(error)) {
        throw new NotFoundException('EV video not found');
      }
      throw error;
    }
  }
}
