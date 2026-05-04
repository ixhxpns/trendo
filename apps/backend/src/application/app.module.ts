import { Module } from '@nestjs/common';

import { CommonModule } from '@Common';

import { AuthModule } from './modules/auth/auth.module';
import { UserModule } from './modules/user/user.module';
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
// Default admin auto-seed removed for security (issue #5).
// Bootstrap a real admin via apps/backend/scripts/bootstrap-admin.ts
// running it through `aws ecs execute-command` after deploy.
export class AppModule {}
