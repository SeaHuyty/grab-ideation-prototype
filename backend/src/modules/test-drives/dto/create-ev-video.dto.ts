import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, Matches } from 'class-validator';
import { IsHttpsUrl } from '../../../common/decorators/is-https-url.decorator.js';
import {
  IsLocalizedText,
  LocalizedTextDto,
} from '../../../common/dto/localized-text.dto.js';

export class CreateEvVideoDto {
  @IsLocalizedText()
  title: LocalizedTextDto;

  /** Who posted the video and the vehicle, such as "ONiON · EV moto". */
  @IsLocalizedText()
  source: LocalizedTextDto;

  @ApiProperty({ example: '12:32', description: 'M:SS or H:MM:SS' })
  @Matches(/^(\d{1,2}:[0-5]\d|[0-5]?\d):[0-5]\d$/, {
    message: '$property must be a length like 12:32 or 1:02:45',
  })
  duration: string;

  @ApiProperty({
    example: 'https://i.ytimg.com/vi/Ai7UUW4wOAw/mqdefault.jpg',
    description: 'A link to a wide (16:9) cover picture',
  })
  @IsHttpsUrl()
  thumbnailUrl: string;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    example: 'https://youtu.be/Ai7UUW4wOAw',
    description:
      'YouTube, Facebook or TikTok link. Without it, drivers see "Coming soon"',
  })
  @IsOptional()
  @IsHttpsUrl()
  videoUrl?: string | null;
}
