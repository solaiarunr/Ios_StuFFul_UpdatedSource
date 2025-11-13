//
//  configh.h
//  HSJoysale
//
//  Created by BTMani on 21/12/15.
//  Copyright © 2015 Hitasoft. All rights reserved.
//

#ifndef config_h
#define config_h

//app name
#define AppName @"Stufful"


//API Service
#define apiusername @"joySale"
#define apipassword @"0RWK9XM8"

#define GOOGLE_API_KEY @"AIzaSyAM5T37UuEq-oLlvKHAB3LlCOm4brd6H8k"
//#define BASE_URL @"https://stufful.com/dev/"
//#define BASE_URL @"https://stufful.com/" //Live working URL
// MARK: Before Coustom work Url (4 Dec 2023)
//#define BASE_URL @"https://appservices.hitasoft.in/stuful/"
//#define chatURL @"https://stufful.com:8081"

//MARK: Custom Work Url (4 Dec 2023)
//#define BASE_URL @"https://appservices.hitasoft.in/svad_stufful/"
//#define chatURL @"https://appservices.hitasoft.in:8881"
//#define VideoPlay_URL @"https://appservices.hitasoft.in:3330"

//https://stuffmarket.app/

#define BASE_URL @"https://stuffmarket.app/"
#define chatURL @"https://stuffmarket.app:8881"
//#define BASE_URL @"https://stufful.com/"
//#define chatURL @"https://stufful.com:8881"
#define VideoPlay_URL @"https://stuffmarket.app:3330"
#define VIDEO_PATH @"/media/streams/"
#define THUMB_PATH @"/media/stream_thumbs/"
#define coverImageURL @"https://stuffmarket.app:3330/media/stream_thumbs/"
//#define coverImageURL @"https://appservices.hitasoft.in:3330/media/stream_thumbs/"
//API SERVICE
#define siteurl [NSString stringWithFormat:@"%@api/",BASE_URL]
#define mediaurl [NSString stringWithFormat:@"%@media/user/",BASE_URL]
#define uploadImageURL [NSString stringWithFormat:@"%@api/uploadimage",BASE_URL]
#define appimageURL [NSString stringWithFormat:@"%@media/item",BASE_URL]
#define userURL [NSString stringWithFormat:@"%@media/user",BASE_URL]
#define webroot [NSString stringWithFormat:@"%@tos.html",BASE_URL]
#define resizemediaurl  [NSString stringWithFormat:@"%@user/resized/40/",BASE_URL]
#define profileURL  [NSString stringWithFormat:@"%@profile/",BASE_URL]
#define generalSite [NSString stringWithFormat:@"%@",BASE_URL]
#define InviteURL [NSString stringWithFormat:@"%@",BASE_URL]
#define restSiteURL [NSString stringWithFormat:@"%@api/",BASE_URL]
#define restAuth @"api_username=joySale&api_password=0RWK9XM8"
#define mapURL @"https://maps.google.com/maps/api/staticmap?center="


//UPload URL
#define uploadVideourl [NSString stringWithFormat:@"%@/api/hts_uploadstream",VideoPlay_URL]

//PUSH NOTIFICATION
#define devicemodeValue @"1" // 0 development , 1 live

#endif /* configh_h */
