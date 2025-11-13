//
//  HSUtility.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 09/11/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import "HSUtility.h"
#import "welcomeScreen.h"

@implementation HSUtility
+(CGFloat)adjustablePadding{
    if (@available(iOS 11.0, *)) {
        return -10;
    }
    else {
        return 0;
    }
    return 0;
}
+(void)adminDisable{
    AppDelegate * delegate;
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[NSString stringWithFormat:@"Your account has been disabled by the Administrator. Please press ok to signout"] preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                             //BUTTON OK CLICK EVENT
                             [delegate.window.rootViewController dismissViewControllerAnimated:true completion:nil];
                             [self deleteLocalDatas];
                         }];
    [alert addAction:ok];
    [delegate.window.rootViewController presentViewController:alert animated:YES completion:nil];
}
+(void)processFilterArray{
   AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    NSMutableArray * rangeArray = [[NSMutableArray alloc] init];
    NSMutableArray * multilevelArray = [[NSMutableArray alloc] init];
    NSMutableArray * dropdownArray = [[NSMutableArray alloc] init];
    NSMutableDictionary * paramFilter = [[NSMutableDictionary alloc] init];
    
    for (NSDictionary * filterDict in [delegate.HomeSearchArray objectAtIndex:10]) {
        NSString * filter_type = [filterDict valueForKey:@"type"];
        if ([filter_type isEqualToString:@"range"]) {
            NSMutableDictionary * rangeDict = [[NSMutableDictionary alloc] init];
            NSString * maxValue;
            NSString * minValue;
            
            if ([[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_max_value"]]isEqualToString:@""]) {
                maxValue = [filterDict valueForKey:@"max_value"];
            }else{
                maxValue = [filterDict valueForKey:@"sel_max_value"];
            }
            
            if ([[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"sel_min_value"]]isEqualToString:@""]) {
                minValue = [filterDict valueForKey:@"min_value"];
            }else{
                minValue = [filterDict valueForKey:@"sel_min_value"];
            }
            
            [rangeDict setValue:maxValue forKey:@"max_value"];
            [rangeDict setValue:minValue forKey:@"min_value"];
            [rangeDict setValue:[filterDict valueForKey:@"parent_id"] forKey:@"id"];
            [rangeArray addObject:rangeDict];
        }else if ([filter_type isEqualToString:@"dropdown"]){
            if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]]isEqualToString:@""]) {
                [dropdownArray addObject:[filterDict valueForKey:@"child_id"]];
            }
        }else{
            if (![[NSString stringWithFormat:@"%@",[filterDict valueForKey:@"child_id"]] isEqualToString:@""]) {
                [multilevelArray addObject:[filterDict valueForKey:@"child_id"]];
            }
        }
    }
    [paramFilter setValue:rangeArray forKey:@"range"];
    [paramFilter setValue:multilevelArray forKey:@"multilevel"];
    [paramFilter setValue:dropdownArray forKey:@"dropdown"];
    NSError *error;
    NSString *jsonString;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:paramFilter
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    [delegate.HomeSearchArray replaceObjectAtIndex:12 withObject:jsonString];
}

+ (BOOL)validateUrl:(NSString *)link {
    NSString *regex = @"(?i)(http|https)(:\\/\\/)([^ .]+)(\\.)([^ \n]+)";
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", regex];
    return [predicate evaluateWithObject:link];
}
+ (void)deleteLocalDatas{
    AppDelegate * delegate;
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
        NSUserDefaults*defaultuser=[NSUserDefaults standardUserDefaults];
        [defaultuser removeObjectForKey:@"USERID"];
        [defaultuser removeObjectForKey:@"user_name"];
        [defaultuser removeObjectForKey:@"photo"];
        [defaultuser removeObjectForKey:@"full_name"];
        [defaultuser removeObjectForKey:@"selectplan"];
        [defaultuser removeObjectForKey:@"currencysymbol"];
        [defaultuser removeObjectForKey:@"Bankacname"];
         [defaultuser removeObjectForKey:@"Bankacnum"];
        [defaultuser synchronize ];
        [self deleteDeviceForDeviceToken];
        delegate.tabID = 0;
        delegate.tabViewControllerObj = [[TabViewController alloc]initWithNibName:@"TabViewController" bundle:nil];
        delegate.navi = [[AHKNavigationController alloc]initWithRootViewController:delegate.tabViewControllerObj];
        [delegate.navi setNavigationBarHidden:YES];
        delegate.window.rootViewController = delegate.navi;
        [delegate.userIDArray removeAllObjects];
        [delegate.userIDArray removeAllObjects];
        welcomeScreen *firstpageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [firstpageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
    firstpageObj.modalPresentationStyle = UIModalPresentationFullScreen;
        [delegate.window.rootViewController presentViewController:firstpageObj animated:YES completion:nil];
}
#pragma mark - Signout proxy
+(void) deleteDeviceForDeviceToken{
    
    AppDelegate * delegate;
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else{
    if ([delegate.devicetokenArray count]!=0)
    {
        if ([delegate.devicetokenArray count]!=0)
        {
            UIDevice *device = [UIDevice currentDevice];
            NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@pushsignout",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=%@",restAuth,currentDeviceId];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if (data!=nil)
                {
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                        });
                        
                    }
                }
            }];
            [dataTask resume];
        }
    }
    }
}
@end
