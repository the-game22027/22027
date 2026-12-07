import { Global, Module } from '@nestjs/common';
import { AppConfig } from '../config';
import { LocalDiskObjectStorage } from './local-disk-object-storage';
import { OBJECT_STORAGE, type ObjectStorage } from './object-storage';
import { S3ObjectStorage } from './s3-object-storage';

@Global()
@Module({
  providers: [
    {
      provide: OBJECT_STORAGE,
      inject: [AppConfig],
      useFactory: (config: AppConfig): ObjectStorage => {
        if (config.storage.driver === 's3') {
          return new S3ObjectStorage({
            bucket: config.storage.s3.bucket!,
            region: config.storage.s3.region,
            endpoint: config.storage.s3.endpoint!,
            accessKeyId: config.storage.s3.accessKeyId!,
            secretAccessKey: config.storage.s3.secretAccessKey!,
            publicBaseUrl: config.storage.publicBaseUrl,
          });
        }
        return new LocalDiskObjectStorage(config.storage.localDir, config.storage.publicBaseUrl);
      },
    },
  ],
  exports: [OBJECT_STORAGE],
})
export class StorageModule {}
