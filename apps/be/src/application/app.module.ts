import type { OnApplicationBootstrap } from '@nestjs/common';
import { Module } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { CommonModule, RabbitExchanges } from '@Common';

import { AuthModule } from './modules/auth/auth.module';
import { UserModule } from './modules/user/user.module';
import { User } from './modules/user/models/user.model';
import { RmqUserEvents } from './modules/user/enums/rmqs.enum';
import { PublicController } from './app.controller';
import { MailModule } from './modules/mail/mail.module';
import { CodeModule } from './modules/code/code.module';
import { BodyMeasurementModule } from './modules/body-measurements/body-measurement.module';
import { StyleModule } from './modules/style/style.module';
import { OccasionModule } from './modules/occasion/occasion.module';
import { ColorModule } from './modules/color/color.module';
import { PatternModule } from './modules/patterns/pattern.module';
import { ExpectationModule } from './modules/expectation/expectation.module';
import { ItemModule } from './modules/item/item.module';
import { CategoryModule } from './modules/category/category.module';
import { SubcategoryModule } from './modules/subcategory/subcategory.module';
import { OutfitModule } from './modules/outfit/outfit.module';
import { WearsModule } from './modules/wear/wear.module';
import { AestheticModule } from './modules/aesthetic/aesthetic.module';
import { BrandModule } from './modules/brand/brand.module';
import { CalendarModule } from './modules/calendar/calendar.module';
import { StatisticsModule } from './modules/statistics/statistics.module';
import { SupercategoryModule } from './modules/supercategory/supercategory.module';
import { ChildThemeModule } from './modules/child-theme/child-theme.module';
import { GeocodingModule } from './modules/geocoding/gecoding.module';
import { WeatherModule } from './modules/weather/weather.module';
import { OutfitCheckModule } from './modules/ai-stylist/outfit-check.module';
import { InspirationModule } from './modules/inspiration/inspiration.module';
import { ShoppingModule } from './modules/shopping/shopping.module';
import { WishlistModule } from './modules/wishlist/wishlist.module';
import { SubscriptionModule } from './modules/subscription/subscription.module';

@Module({
    imports: [
        CommonModule,
        AuthModule,
        UserModule,
        MailModule,
        CodeModule,
        BodyMeasurementModule,
        StyleModule,
        ChildThemeModule,
        OccasionModule,
        ColorModule,
        PatternModule,
        ExpectationModule,
        ItemModule,
        SupercategoryModule,
        CategoryModule,
        SubcategoryModule,
        OutfitModule,
        WearsModule,
        AestheticModule,
        BrandModule,
        CalendarModule,
        StatisticsModule,
        GeocodingModule,
        WeatherModule,
        OutfitCheckModule,
        InspirationModule,
        ShoppingModule,
        WishlistModule,
        SubscriptionModule,
    ],
    controllers: [PublicController],
    providers: [],
})
export class AppModule implements OnApplicationBootstrap {
    constructor(
        @InjectDataSource() private readonly dataSource: DataSource,
        private readonly amqp: AmqpConnection,
    ) {}

    onApplicationBootstrap() {
        return this.dataSource.transaction(async (manager) => {
            const count = await manager.count(User);

            if (count) {
                return;
            }

            const user = await manager.save(
                User,
                manager.create(User, {
                    name: 'admin',
                    lastName: 'admin',
                    email: 'admin@gmail.com',
                    password: 'admin123!',
                    efaEnabled: false,
                    verified: true,
                }),
            );

            void this.amqp.publish(
                RabbitExchanges.EVENTS,
                RmqUserEvents.Created,
                user,
            );
        });
    }
}
