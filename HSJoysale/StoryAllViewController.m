//
//  StoryAllViewController.m
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 21/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import "StoryAllViewController.h"
#import "VideoTableViewCell.h"
#import "ItemDetailPage.h"
#import "ProfileDetailPage.h"
#import "welcomeScreen.h"

@interface StoryAllViewController ()

@end
@implementation StoryAllViewController

@synthesize videoId;
@synthesize backBtn;
@synthesize videoArray;
@synthesize playback_url;
@synthesize currentPlayerIndex;
@synthesize fromNav;
@synthesize type;
@synthesize itsLiked;
@synthesize searchyes;
@synthesize limityes;
@synthesize hts_Video_passingParams;
@synthesize hts_videoParamsArray;

- (void)viewDidLoad {
    [super viewDidLoad];
//    videoArray = [[NSMutableArray alloc] initWithCapacity:0];
    
//    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
//    if ([searchyes isEqualToString:@"Yes"]){
//        limityes = @"1";
//    }else{
//        limityes = @"20";
//    }
//    fromNav = @"";
//    type = @"";
    //comment video loadmore issue
//    [self configUI];
}
//- (void)didReceiveMemoryWarning {
//    NSLog(@"didReceiveMemoryWarning");
//    [super didReceiveMemoryWarning];
//}

//- (void)dealloc {
//    // Release any properties or ivars
//    __weak typeof(self) weakSelf = self;
//    [weakSelf.VideotableView release];
//    [videoArray release];
//    [videoId release];
//    [backBtn release];
//    [playback_url release];
//    [currentPlayerIndex release];
//    [fromNav release];
//    [type release];
//    [itsLiked release];
//    [searchyes release];
//    [limityes release];
//    [hts_Video_passingParams release];
//    [hts_videoParamsArray release];
//    [currentPlayerIndex release];
//    [weakSelf.timer release];
//    [weakSelf.progressTimer release];
//    [self removeObservers];
//    // Always call [super dealloc] last to ensure proper cleanup
//    [super dealloc];
//}
- (void)dealloc {
    //NSLog(@"%@ deallocated", NSStringFromClass([self class]));
    [super dealloc];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
//    dispatch_async(dispatch_get_main_queue(), ^{
        delegate.detailArraySelectedIndex = detailSelectedIndex;
        [delegate.detailPageArray removeAllObjects];
        [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
        self.navigationController.navigationBarHidden = YES;
        self.tabBarController.tabBar.hidden = YES;
    weakSelf.VideotableView.pagingEnabled = YES;
        //NSLog(@"LikeSuccess: %@",delegate.likedyes);
        [self configUI];
        [self startTimer];
//    });
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.navigationController.navigationBarHidden = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
//    dispatch_async(dispatch_get_main_queue(), ^{
        self.navigationController.navigationBarHidden = NO;
        [self stopAllPlayer:YES];
       weakSelf.isPlayVideo = NO;
        [[NSNotificationCenter defaultCenter] removeObserver:self];
//    });
    [weakSelf.timer invalidate];
    weakSelf.timer = nil;
//    [videoArray release];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self

    [self stopAllPlayer:YES];
    dispatch_async(dispatch_get_main_queue(), ^{
        [videoArray release]; // the view did disappeared. release video array
    });
   weakSelf.isPlayVideo = NO;
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (id)safeObjectAtIndex:(NSUInteger)index inArray:(NSArray *)array {
    if (index < array.count) {
        return [array objectAtIndex:index];
    } else {
        //NSLog(@"Error: Index %lu is out of bounds for array with count %lu", (unsigned long)index, (unsigned long)array.count);
        return nil; // Return nil or a default value
    }
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (void)removeObservers {
    //NSLog(@"laterdone");
    [self stopAllPlayer:YES];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
}

- (void) configUI{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    //NSLog(@"SearchUser: %@",searchyes);
    videoArray = [[NSMutableArray alloc] initWithCapacity:0];
    fromNav = @"";
    type = @"";

    [self apiCallingFunction:apiusername api_password:apipassword offset:@"0" limit:@"20" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:@"after"];
    
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self.navigationController.navigationBar setHidden:YES];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [weakSelf.VideotableView registerNib:[UINib nibWithNibName:@"VideoTableViewCell" bundle:nil] forCellReuseIdentifier:@"VideoTableViewCell"];
    
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backfunc) forControlEvents:UIControlEventTouchUpInside];
}

- (void)startTimer {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    // Player Timer
    if (weakSelf.timer != nil) {
        [weakSelf.timer invalidate];
       weakSelf.timer = nil;
    }
   weakSelf.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateTimer) userInfo:nil repeats:YES];
    
    // Progress Timer
    if (weakSelf.progressTimer != nil) {
        [weakSelf.progressTimer invalidate];
       weakSelf.progressTimer = nil;
    }
   weakSelf.progressTimer = [NSTimer scheduledTimerWithTimeInterval:0.1 target:self selector:@selector(updateProgressTimer)
                                                        userInfo:nil
                                                         repeats:YES];
}
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password offset:(NSString *)offset limit:(NSString *)limit user_id:(NSString *)user_id video_id:(NSString *)video_id type:(NSString *)type
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
    NSString *urlString = [NSString stringWithFormat:@"%@hts_videos",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate;
    //NSLog(@"StoryArray: %@",hts_videoParamsArray);
    if ([[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]!=NULL)
    {
 //       user_id = user_id;
//        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=%@&video_id=%@&type=%@",restAuth,offset,limit,user_id,video_id,type];
        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=%@&video_id=%@&type=%@",hts_videoParamsArray,offset,limit,user_id,video_id,type];
    }else{
//        user_id = @"";
        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=&video_id=%@&type=%@",restAuth,offset,limit,video_id,type];
    }
    
    if(hts_videoParamsArray.count>0){
        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=%@&video_id=%@",[hts_videoParamsArray objectAtIndex:0],offset,limit,user_id,video_id];
    }else{
        userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=&video_id=%@",restAuth,offset,limit,video_id];

    }
    //    userUpdate =[NSString stringWithFormat:@"%@&offset=%@&limit=%@&user_id=%@&video_id=%@&type=%@",_hts_Video_passingParams,offset,limit,user_id,video_id,type];

    
    NSLog(@"BASEURL:%@",url);
    NSLog(@"PARAMS:%@",userUpdate);
    
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            //NSLog(@"Error: %@", error.localizedDescription);
            return;  // Early exit on error
        }

        NSError *parseError = nil;
        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];

        if (parseError) {
            //NSLog(@"Parse error: %@", parseError.localizedDescription);
            return;  // Handle JSON parsing errors
        }

        if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSLog(@"result: %@", [responseDictionary objectForKey:@"result"]);
                
                if ([offset isEqual:@"0"]) {
                    [videoArray removeAllObjects];
                }

                NSArray *resultArray = [responseDictionary objectForKey:@"result"];
                if (resultArray && [resultArray isKindOfClass:[NSArray class]]) {
                    for (NSDictionary *videoDictionary in resultArray) {
                        if ([videoDictionary isKindOfClass:[NSDictionary class]]) {
                            @autoreleasepool {
                                [videoArray addObject:videoDictionary];
                            }
                            NSLog(@"videoArray Count --> %lu", (unsigned long)videoArray.count);
                            //NSLog(@"Video_playbackurl: %@", videoDictionary[@"playback_url"]);
                            playback_url = videoDictionary[@"playback_url"];
                        }
                    }
                }

                //NSLog(@"VIDEOARRAY: %@", videoArray);
                [weakSelf.VideotableView reloadData];
            });

        } else if ([[responseDictionary objectForKey:@"status"] isEqualToString:@"error"]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [HSUtility adminDisable];
            });
        }
    }];

    [dataTask resume];

}

-(void) backfunc
{
    __weak typeof(self) weakSelf = self;
    [weakSelf.VideotableView release];
//    [videoArray release]; //Once Disappear the view then release
    [videoId release];
    [backBtn release];
    [currentPlayerIndex release];
    [fromNav release];
    [type release];
    [itsLiked release];
    [searchyes release];
    [limityes release];
    [hts_Video_passingParams release];
    [hts_videoParamsArray release];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [self.tabBarController.tabBar setHidden:NO];
    [delegate.tabViewControllerObj.tabBarController showNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)shareBtnTapped
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
//    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    
    NSUInteger row = currentIndexPath.row;
    //NSLog(@"LikeSuccess: %@",delegate.likedyes);
    //    NSString * productURLString = [[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"playback_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString * productURLString = [NSString stringWithFormat:@"%@%@%@",VideoPlay_URL,VIDEO_PATH,[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"playback_url"] stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]]];
    //NSLog(@"AC: %@",productURLString);
    NSArray * activityItems = @[[NSString stringWithFormat:@"%@",[delegate attributestringtostring:[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_tittle"]]],[NSURL URLWithString:productURLString]];
    
    //    //NSLog(@"AC: %@",activityItems);
    NSArray * applicationActivities = nil;
    NSArray * excludeActivities = @[UIActivityTypeAssignToContact, UIActivityTypeCopyToPasteboard, UIActivityTypePostToWeibo, UIActivityTypePrint, UIActivityTypeMessage];
    
    UIActivityViewController * activityController = [[[UIActivityViewController alloc] initWithActivityItems:activityItems applicationActivities:applicationActivities] autorelease];
    activityController.excludedActivityTypes = excludeActivities;
    [self.view.window.rootViewController presentViewController:activityController animated:YES completion:nil];
}
#pragma mark  redirect to profile

-(void)usergesterAction:(UITapGestureRecognizer *) sender                                   //MARK: QA Fixes
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    //NSLog(@"clicking");
    if([[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"publisher_id"]==0){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:[delegate.languageDict objectForKey:@"user_not_registered_yet"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
        }];
        [alert addAction:yesButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
    }else{
        ProfileDetailPage * newprofilePageObj = [[[ProfileDetailPage alloc]init]autorelease] ;
        [newprofilePageObj loadingUserDetails:[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"publisher_id"]];
        
        [self.navigationController pushViewController:newprofilePageObj animated:NO];
    }
}

-(void) likeButtonTapped:(id)sender
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        //        if (itemEnableFlag)
        //        {
        if(Likeflag){
            Likeflag = NO;
            [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
            cell.likeBtn.alpha = 1.0f;
            itsLiked = @"false";
        }
        else
        {
            Likeflag = YES;
            [cell.likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
            cell.likeBtn.alpha = 1.0f;
            itsLiked = @"true";
        }
        
        
        //        [self startFlashingbutton];
        //            [self performSelectorInBackground:@selector(LikeItemAPI) withObject:nil];
        [self performSelectorOnMainThread:@selector(LikeItemAPI) withObject:nil waitUntilDone:YES];
        //        }
        //        else
        //        {
        //            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        //        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
//        [pageObj setModalPresentationStyle:UIModalPresentationFullScreen];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}
-(void) LikeItemAPI
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
    NSString *urlString = [NSString stringWithFormat:@"%@Itemlike",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    
    NSUInteger row = currentIndexPath.row;
    
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
    // NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    
    //NSLog(@"BASEURL:%@",url);
    //NSLog(@"PARAMS:%@",userUpdate);
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            int likecount=[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"] intValue];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                //NSLog(@"RESULT:%@",responseDictionary);
                if([[responseDictionary objectForKey:@"result"]isEqualToString:@"Item Liked Successfully"])
                {
                    likecount=likecount+1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
//                       [[self safeObjectAtIndex:row inArray:videoArray]setObject:@"yes" forKey:@"liked"];
                        NSMutableDictionary *mutableVideoDictionary = [videoArray[row] mutableCopy];
                        [mutableVideoDictionary setObject:@"yes" forKey:@"liked"];
                        videoArray[row] = mutableVideoDictionary;
                        [mutableVideoDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        videoArray[row] = mutableVideoDictionary;
                        
                        //                        [[self safeObjectAtIndex:row inArray:videoArray]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        //MARK: Like Count label hidden
                        if([[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue]==0){
                            
                            // Create the shadow
                            NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
                            shadow.shadowColor = [UIColor lightGrayColor];
                            shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
                            shadow.shadowBlurRadius = 1.0;
                            
                            // Create the attributes dictionary
                            NSDictionary *attributes = @{
                                NSShadowAttributeName: shadow,
                                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                                NSForegroundColorAttributeName: [UIColor whiteColor]
                            };
                            
                            // Create the attributed string
                            NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", [self abbreviateNumber:[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue] withDecimal:2]] attributes:attributes]autorelease];
                            [cell.likeCountLbl setAttributedText:attributedText];
                            
                        }else{
                            // Create the shadow
                            NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
                            shadow.shadowColor = [UIColor lightGrayColor];
                            
                            shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
                            shadow.shadowBlurRadius = 1.0;
                            
                            // Create the attributes dictionary
                            NSDictionary *attributes = @{
                                NSShadowAttributeName: shadow,
                                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                                NSForegroundColorAttributeName: [UIColor whiteColor]
                            };
                            
                            // Create the attributed string
                            NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", [self abbreviateNumber:[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue] withDecimal:2]] attributes:attributes]autorelease];
                            
                            [cell.likeCountLbl setAttributedText:attributedText];
                        }
                        
                    });
                }else{
                    
                    likecount=likecount-1;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        //                        [[self safeObjectAtIndex:row inArray:videoArray]setObject:@"no" forKey:@"liked"];
                        //                        [[self safeObjectAtIndex:row inArray:videoArray]setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        NSMutableDictionary *mutableVideoDictionary = [videoArray[row] mutableCopy];
                        [mutableVideoDictionary setObject:@"no" forKey:@"liked"];
                        videoArray[row] = mutableVideoDictionary;
                        [mutableVideoDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                        videoArray[row] = mutableVideoDictionary;
                        //MARK: Like Count label hidden
                        //                        if([[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue]==0){
                        //                            [cell.likeCountLbl setText:[NSString stringWithFormat:@"%@",[self abbreviateNumber:[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue] withDecimal:2]]];
                        //                        }else{
                        //                            [cell.likeCountLbl setText:[NSString stringWithFormat:@"%@",[self abbreviateNumber:[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"likes_count"]intValue] withDecimal:2]]];
                        //                        }
                        
                        // Create the shadow
                        NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
                        shadow.shadowColor = [UIColor lightGrayColor];
                        shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
                        shadow.shadowBlurRadius = 1.0;
                        
                        // Create the attributes dictionary
                        NSDictionary *attributes = @{
                            NSShadowAttributeName: shadow,
                            NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                            NSForegroundColorAttributeName: [UIColor whiteColor]
                        };
                        
                        // Create the attributed string
                        NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%d", [[[self safeObjectAtIndex:row inArray:videoArray] objectForKey:@"likes_count"] intValue]] attributes:attributes]autorelease];
                        
                        
                        [cell.likeCountLbl setAttributedText:attributedText];
                        
                        
                    });
                    
                }
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
-(void) showPendingapprovalAlert
{
    //    UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
    //                                                                        message:[delegate.languageDict objectForKey:@"Product is waiting for admin Approval"]preferredStyle: UIAlertControllerStyleAlert];
    //    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
    //                                                          style: UIAlertActionStyleDestructive
    //                                                        handler: ^(UIAlertAction *action) {
    //                                                            [navigationController popToRootViewControllerAnimated:YES];
    //                                                        }];
    //    [controller addAction: alertAction];
    //    [self presentViewController: controller animated: YES completion: nil];
    
}
#pragma mark - LIKE button performance

#pragma mark views and likes in short code

-(NSString *)abbreviateNumber:(int)num withDecimal:(int)dec {
    
    NSString *abbrevNum = [NSString stringWithFormat:@"%d",num];
    float number = (float)num;
    
    NSArray *abbrev = @[@"K", @"M", @"B"];
    
    for (int i = (unsigned)[abbrev count]-1; i >= 0; i--) {
        
        // Convert array index to "1000", "1000000", etc
        int size = pow(10,(i+1)*3);
        
        if(size <= number) {
            // Here, we multiply by decPlaces, round, and then divide by decPlaces.
            // This gives us nice rounding to a particular decimal place.
            number = round(number*dec/size)/dec;
            
            NSString *numberString = [self floatToString:number];
            
            // Add the letter for the abbreviation
            abbrevNum = [NSString stringWithFormat:@"%@%@", numberString, [abbrev objectAtIndex:i]];
        }
    }
    return abbrevNum;
}
#pragma  mark - Update product Views

-(void) increaseViewCount
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
    NSString *urlString = [NSString stringWithFormat:@"%@updateview",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"USERID"]!=NULL){
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@",restAuth,[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
    }else{
        userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=",restAuth,[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
    }
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(void)morePopUpNew{
    
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    if (!morePopUpEnable){
        morePopUpEnable = true;
        
        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
            morePopUpEnable = false;
            [self dismissViewControllerAnimated:YES completion:^{
            }];
        }]];
        
        if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"publisher_id"]])
        {
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"delete_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                morePopUpEnable = false;
                [self.view endEditing:YES];
                [self deleteProduct];
            }]];
        }else{
            /*
             if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"make_offer"]uppercaseString]isEqualToString:@"0"] && delegate.buynowModuleFlag)
             {
             [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"make_an_offer"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
             morePopUpEnable = false;
             [view endEditing:YES];
             [self makeAnOfferPopup];
             }]];
             }
             if ([[[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"exchange_buy"]uppercaseString]isEqualToString:@"1"] && delegate.exchangeModuleFlag)
             {
             
             [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"create_exchange"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
             morePopUpEnable = false;
             [view endEditing:YES];
             [self swapButtonTapped];
             }]];
             }
             */
            if ([[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
            {
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"undo_report"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self reportThisItem];
                }]];
                
            }else{
                [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"report_product"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                    morePopUpEnable = false;
                    [self.view endEditing:YES];
                    [self reportThisItem];
                }]];
            }
            
        }
        
        // Present action sheet.
        [self presentViewController:actionSheet animated:YES completion:nil];
    }
}
#pragma mark - Report product
-(void)reportThisItem
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        NSString * message;
        if ([[[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"report"]uppercaseString]isEqualToString:@"YES"])
        {
            message = [delegate.languageDict objectForKey:@"Did you like to undo report this item?"];
        }
        else
        {
            message = [delegate.languageDict objectForKey:@"Did you like to report this item?"];
        }
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            //-(void)reportitem:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)item_id ;
            
            NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
            NSString *urlString = [NSString stringWithFormat:@"%@reportitem",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //NSLog(@"ReportApi: %@",url);
            //NSLog(@"PeportParams: %@",userUpdate);
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    //NSLog(@"ReportApiResponse: %@",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            
                            if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Reported Successfully"]) {
                                NSMutableDictionary *mutableVideoDictionary = [videoArray[row] mutableCopy];
                                [mutableVideoDictionary setObject:@"yes" forKey:@"report"];
                                videoArray[row] = mutableVideoDictionary;
                                
                                //            [[self safeObjectAtIndex:row inArray:videoArray]setObject:@"yes" forKey:@"report"];
                                [reportItemLabel setText:[delegate.languageDict objectForKey:@"undo_report"]];
                                [reportBtn setTitle:[delegate.languageDict objectForKey:@"undo_report"] forState:UIControlStateNormal];
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"reported_successfully"] tag:0];
                                
                            }
                            else
                            {
                                //              [[self safeObjectAtIndex:row inArray:videoArray]setObject:@"no" forKey:@"report"];
                                NSMutableDictionary *mutableVideoDictionary = [videoArray[row] mutableCopy];
                                [mutableVideoDictionary setObject:@"no" forKey:@"report"];
                                videoArray[row] = mutableVideoDictionary;
                                [reportItemLabel setText:[delegate.languageDict objectForKey:@"report_product"]];
                                [reportBtn setTitle:[delegate.languageDict objectForKey:@"report_product"] forState:UIControlStateNormal];
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"unreported_successfully"] tag:0];
                            }
                        });
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                }
            }];
            [dataTask resume];
        }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction * action) {
            //Handle no, thanks button
        }];
        
        [alert addAction:noButton];
        [self presentViewController:alert animated:YES completion:nil];
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
    
}
#pragma mark - Alert
-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: @""
                                                                        message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
        
    }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

#pragma  mark  Mark product as sold and end promotion
-(void) markAsSold
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    [self closePopup];
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
    NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&value=1&item_id=%@",restAuth,[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                    }else{
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                    }
                    //       [self settingSubViewsToMainView];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
#pragma  mark - Again sell sold out products

-(void) backToSale
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    [self closePopup];
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
    NSString *urlString = [NSString stringWithFormat:@"%@solditem",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&value=0&item_id=%@",restAuth,[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if([[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"item_status"]] isEqualToString:@"onsale"]){
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"sold" forKey:@"item_status"];
                    }else{
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"onsale" forKey:@"item_status"];
                        [[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]setObject:@"Normal" forKey:@"promotion_type"];
                    }
                    //         [self settingSubViewsToMainView];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}
#pragma  mark  Delete own products

-(void) deleteProduct
{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                 message:[delegate.languageDict objectForKey:@"Do you want to surely delete this product?"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
        NSMutableURLRequest *urlRequest = [[[NSMutableURLRequest alloc]init]autorelease];
        NSString *urlString = [NSString stringWithFormat:@"%@deleteproduct",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //NSLog(@"DeleteBaseUrl: %@",url);
        //NSLog(@"DeleteParams: %@",userUpdate);
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                //NSLog(@"DeleteResponse: %@", responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if([[responseDictionary objectForKey:@"status"] isEqualToString:@"true"]){
                            delegate.deleteProduct=@"YES";
                        }
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:nil
                                                     message:[delegate.languageDict objectForKey:@"product_deleted_duccessfully"]
                                                     preferredStyle:UIAlertControllerStyleAlert];
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action) {
                            //for ok
                            [self.tabBarController.tabBar setHidden:NO];
                            [delegate.tabViewControllerObj.tabBarController showNewTabBar];
                            [self.navigationController popViewControllerAnimated:YES];
                        }];
                        
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        
                        
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    }];
    [alert addAction:yesButton];
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
    }];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    
    
    [self closePopup];
}
-(void)makeAnOfferPopup
{
    
    [self closePopup];
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        if (itemEnableFlag)
        {
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontBold size:16]];
            // [typeYourOfferTxtView setKeyboardType:UIKeyboardTypeDecimalPad];
            
            [makeAnOfferBG setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.7f]];
            [makeAnOffUserImageView.layer setCornerRadius:35];
            [makeAnOfferBG setHidden:NO];
            makeAnOfferBG.frame = CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight);
            [self.view bringSubviewToFront:makeAnOfferBG];
            
            
            makeAnOffUserImageView.layer.borderWidth = 2;
            makeAnOffUserImageView.layer.borderColor = [UIColor whiteColor].CGColor;
            [makeAnOffUserImageView.layer setMasksToBounds:YES];
            [makeAnOffUserImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_img"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            
            [makeANOfferUserNameLabel setTextColor:AppTextColor];
            [makeANOfferUserNameLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
            [makeANOfferUserNameLabel setTextAlignment:NSTextAlignmentCenter];
            [makeANOfferUserNameLabel setText:[[delegate.detailPageArray objectAtIndex:delegate.detailArraySelectedIndex]objectForKey:@"seller_name"]];
            [makeAnOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            [typeYourOfferTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
            [lblPlaceholder setFont:[UIFont fontWithName:appFontRegular size:16]];
            
        }
        else
        {
            [self performSelectorOnMainThread:@selector(showPendingapprovalAlert) withObject:nil waitUntilDone:YES];
        }
        
    }
    else
    {
        delegate.hideBarFromDetailpage = YES;
        
        welcomeScreen * pageObj = [[welcomeScreen alloc]initWithNibName:@"welcomeScreen" bundle:nil];
        [pageObj setModalPresentationStyle:UIModalPresentationOverFullScreen];
        
        [self.view.window.rootViewController presentViewController:pageObj animated:YES completion:nil];
        //        [navigationController pushViewController:pageObj animated:YES];
        //        [pageObj release];
    }
}
-(void)closePopup{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to selff
    morePopUpEnable = false;
    [weakSelf.popup hideAnimated:TRUE];
}

-(void)viewBtnTapped:(UITapGestureRecognizer *) sender{
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    int tag =(int)(UIGestureRecognizer*)[sender.view tag];
    [itemDetailPageObj detailPageArray:videoArray selectedIndex:tag];
    
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
    NSUInteger row = currentIndexPath.row;
    
    itemDetailPageObj.videoPage= @"true";
    itemDetailPageObj.product_Id = [[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"product_id"];
    itemDetailPageObj.seller_Id = [[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"publisher_id"];
    itemDetailPageObj.category_id = [[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"category_id"];
    itemDetailPageObj.subcategory_id = [[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"subcategory_id"];
    itemDetailPageObj.stream_thum =[[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"stream_thumbnail"];
    //    itemDetailPageObj.video_id = [[self safeObjectAtIndex:row inArray:videoArray]objectForKey:@"video_id"];
    itemDetailPageObj.itsLiked = itsLiked;
    //    itemDetailPageObj.refreshInfo =  ^{
    //        // Code to refresh information
    //        NSLog(@"Refreshing information");
    //    };
    itemDetailPageObj.refreshInfo = ^(BOOL shouldRefresh) {
        if (shouldRefresh) {
            // Code to refresh information
           weakSelf.itsUnLiked = @"Yes";
            //NSLog(@"Refreshing information");
        } else {
           weakSelf.itsUnLiked = @"No";
            //NSLog(@"Not refreshing information");
        }
    };
    
    if ([self.navigationController isEqual:nil]){
        //NSLog(@"nav is nil");
    }else{
        [self.navigationController pushViewController:itemDetailPageObj animated:NO];
    }
    [itemDetailPageObj release];
}


#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return  [videoArray count];
    // Return the number of rows in your data source
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    VideoTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"VideoTableViewCell" forIndexPath:indexPath];
    [cell.productTittleLbl setText:@"TITTLE"];
//    int64_t delayInSeconds = 1; // 3-second delay
//
//       // Get the dispatch queue (can be a custom queue or a global queue)
//       dispatch_queue_t queue = dispatch_get_main_queue(); // You can also use a background queue if needed
//
//       // Calculate the time for dispatch_after
//       dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, delayInSeconds * NSEC_PER_SEC);
//    tableView.userInteractionEnabled = NO;
//       // Execute the block after the delay
//       dispatch_after(delayTime, queue, ^{
//           // Code to be executed after the delay
//           NSLog(@"This is executed after a 1-second delay.");
//           tableView.userInteractionEnabled = YES;
//       });
//    dispatch_async(dispatch_get_main_queue(), ^{

    [cell.productTittleLbl setFont:[UIFont fontWithName: appFontRegular size:18]];
    [cell.productPriceLbl setFont:[UIFont fontWithName:appFontBold size:18]];
    
    [cell.productPriceLbl setText:@"PRICE"];
    cell.playImageView.hidden = YES;
    int indexpathrow = (int)indexPath.row;
    NSString *videoUploadUrl = VideoPlay_URL;
    NSString *videoPath = VIDEO_PATH;
    NSString *imagePath = THUMB_PATH;
    NSString *playbackUrl = [NSString stringWithFormat:@"%@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"playback_url"]];
    NSString *thumpimageUrl = [NSString stringWithFormat:@"%@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"stream_thumbnail"]];
    
    NSString *fullUrl = [NSString stringWithFormat:@"%@%@%@", videoUploadUrl, videoPath, playbackUrl];
    //NSLog(@"iOSVIDEO:%@", fullUrl);
    NSString *thumbUrl = [NSString stringWithFormat:@"%@%@%@", videoUploadUrl, imagePath, thumpimageUrl];
    //NSLog(@"THUMPIMAGEURL->:%@", thumbUrl);
    cell.thumbImage = thumbUrl;
    NSString *escapedUrl = [fullUrl stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    [cell.thumbImageView sd_setImageWithURL:[NSURL URLWithString:thumbUrl] placeholderImage:nil];
    if (escapedUrl) {
        //NSLog(@"escapedUrl: %@", escapedUrl);
        
        NSURL *url = [NSURL URLWithString:escapedUrl];
        if (url) {
            AVPlayerItem *playerItem = [AVPlayerItem playerItemWithURL:url];
            cell.avPlayer = [AVPlayer playerWithPlayerItem:playerItem];
        }
    }
    
    if (cell.avPlayer != nil) {
        cell.playerLayer = [AVPlayerLayer playerLayerWithPlayer:cell.avPlayer];
        cell.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        cell.playerLayer.contentsGravity = kCAGravityResizeAspectFill;
        
        NSString * videoType = [NSString stringWithFormat:@"%@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"video_type"]];
        //NSLog(@"VIDEOTYPE->%@",videoType);
        if (![videoType isEqualToString:@"gallery"]) {
            cell.thumbImageView.contentMode = UIViewContentModeScaleAspectFill;
            cell.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
            cell.playerLayer.contentsGravity = kCAGravityResizeAspectFill;
        } else {
            cell.thumbImageView.contentMode = UIViewContentModeScaleAspectFit;
            cell.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;
            cell.playerLayer.contentsGravity = kCAGravityResize;
        }
        
        cell.playerLayer.frame = cell.playerView.bounds;
        cell.playerLayer.masksToBounds = YES;
        
        CALayer *layer = cell.playerLayer;
        if (layer) {
            [cell.playerView.layer addSublayer:layer];
        }
        
    }
    [cell timeProcess];
    cell.reloadVideo = @"no";
    [cell.productTittleLbl setText:[NSString stringWithFormat:@"%@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"product_tittle"]]];
    //    NSString *currency_code = thumImage[@"currency_symbol"];
    NSString *productprice = [[videoArray objectAtIndex:indexpathrow]objectForKey:@"product_price"];
    if([productprice isEqual: @"0"] || [productprice integerValue]==0){
        [cell.productPriceLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"giving_away"]]];
        [cell.productPriceLbl setTextColor:AppThemeColor];
    }else{
        [cell.productPriceLbl setText:[NSString stringWithFormat:@"%@ %@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"currency_symbol"],[[videoArray objectAtIndex:indexpathrow]objectForKey:@"product_price"]]];
        [cell.productPriceLbl setTextColor:whitecolor];
    }
    
    [cell.profileImageView.maskView setContentMode:UIViewContentModeScaleAspectFit];
    [cell.profileImageView.layer setCornerRadius:cell.profileImageView.frame.size.height / 2];
    
    [cell.profileImageView setBackgroundColor:clearcolor];
    [cell.profileImageView setContentMode: UIViewContentModeScaleAspectFill];
    
    //set shadow
    //MARK: if setMasksToBounds:NO the ImageViewCorner Radius not working
    [cell.outerImgView.layer setShadowColor:[UIColor grayColor].CGColor];
    [cell.outerImgView.layer setShadowOffset:CGSizeMake(0, 2)];
    [cell.outerImgView.layer setShadowOpacity:0.4f];
    [cell.outerImgView.layer setShadowRadius:1.0f];
    [cell.outerImgView.layer setMasksToBounds:NO];
    [cell.outerImgView.layer setShadowPath:[UIBezierPath bezierPathWithRoundedRect:cell.outerImgView.bounds cornerRadius:cell.outerImgView.frame.size.height/2].CGPath];
    
    [cell.profileImageView sd_setImageWithURL:[NSURL URLWithString:[[videoArray objectAtIndex:indexpathrow]objectForKey:@"publisher_image"]]];
    [cell.profileImageView setUserInteractionEnabled:YES];                                       //MARK: QA Fixes
    UITapGestureRecognizer *usergesture = [[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(usergesterAction:)]autorelease];
    [cell.profileImageView addGestureRecognizer:usergesture];
    
    [cell.likeBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        if([[[videoArray objectAtIndex:indexpathrow]objectForKey:@"liked"] isEqualToString:@"yes"]){
            if ([weakSelf.itsUnLiked isEqualToString:@"No"]){
                [cell.likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"true";
                
            }else if ([weakSelf.itsUnLiked isEqualToString:@"Yes"]){
                [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"false";
            }else{
                [cell.likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"true";
            }
        }else{
            if ([weakSelf.itsUnLiked isEqualToString:@"No"]){
                [cell.likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"true";
            }else if ([weakSelf.itsUnLiked isEqualToString:@"Yes"]){
                [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"false";
            }else{
                [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"false";
            }
            //            [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
            //            itsLiked = @"false";
        }
    if ([weakSelf.itsUnLiked isEqualToString:@"No"]){
            int likecount=[[[videoArray objectAtIndex:indexpathrow]objectForKey:@"likes_count"] intValue];
//            likecount = likecount+1;
            NSString *stringValue = [NSString stringWithFormat:@"%d", likecount];
            // Create the shadow
            NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
            shadow.shadowColor = [UIColor lightGrayColor];
            shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
            shadow.shadowBlurRadius = 1.0;
            
            // Create the attributes dictionary
            NSDictionary *attributes = @{
                NSShadowAttributeName: shadow,
                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                NSForegroundColorAttributeName: [UIColor whiteColor]
            };
            
            // Create the attributed string
            NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:stringValue attributes:attributes]autorelease];
            
            [cell.likeCountLbl setAttributedText:attributedText];
            
                NSMutableDictionary *mutableVideoDictionary = [videoArray[indexpathrow] mutableCopy];
                [mutableVideoDictionary setObject:@"yes" forKey:@"liked"];
                videoArray[indexpathrow] = mutableVideoDictionary;
                [mutableVideoDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                videoArray[indexpathrow] = mutableVideoDictionary;
                [cell.likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"true";
                Likeflag = YES;
           
    }else if ([weakSelf.itsUnLiked isEqualToString:@"Yes"]){
            int likecount=[[[videoArray objectAtIndex:indexpathrow]objectForKey:@"likes_count"] intValue];
//            likecount = likecount-1;
            NSString *stringValue = [NSString stringWithFormat:@"%d", likecount];
            
            // Create the shadow
            NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
            shadow.shadowColor = [UIColor lightGrayColor];
            shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
            shadow.shadowBlurRadius = 1.0;
            
            // Create the attributes dictionary
            NSDictionary *attributes = @{
                NSShadowAttributeName: shadow,
                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                NSForegroundColorAttributeName: [UIColor whiteColor]
            };
            
            // Create the attributed string
            NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:stringValue attributes:attributes] autorelease];
            
            
            [cell.likeCountLbl setAttributedText:attributedText];
//            dispatch_async(dispatch_get_main_queue(), ^{
                NSMutableDictionary *mutableVideoDictionary = [videoArray[indexpathrow] mutableCopy];
                [mutableVideoDictionary setObject:@"no" forKey:@"liked"];
                videoArray[indexpathrow] = mutableVideoDictionary;
                [mutableVideoDictionary setObject:[NSString stringWithFormat:@"%d",likecount] forKey:@"likes_count"];
                videoArray[indexpathrow] = mutableVideoDictionary;
                [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
                itsLiked = @"false";
                Likeflag = NO;
//            });
        }else{
            //NSLog(@"COUNT: %@",[[videoArray objectAtIndex:indexpathrow]objectForKey:@"likes_count"]);
            NSString *stringValue = [NSString stringWithFormat:@"%@", [[videoArray objectAtIndex:indexpathrow]objectForKey:@"likes_count"]];
            
            // Create the shadow
            NSShadow *shadow = [[[NSShadow alloc] init]autorelease];
            shadow.shadowColor = [UIColor lightGrayColor];
            shadow.shadowOffset = CGSizeMake(0, 0.5); // Horizontal and vertical offset
            shadow.shadowBlurRadius = 1.0;
            
            // Create the attributes dictionary
            NSDictionary *attributes = @{
                NSShadowAttributeName: shadow,
                NSFontAttributeName: [UIFont fontWithName:appFontRegular size:17],
                NSForegroundColorAttributeName: [UIColor whiteColor]
            };
            
            // Create the attributed string
            NSAttributedString *attributedText = [[[NSAttributedString alloc] initWithString:stringValue attributes:attributes]autorelease];
            
            
            [cell.likeCountLbl setAttributedText:attributedText];
        }
        
        //  [cell.likeBtn setImage:[[UIImage imageNamed:@"unlike_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    if (![[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]isEqualToString:[[videoArray objectAtIndex:indexpathrow]objectForKey:@"publisher_id"]]){
        [cell.likeBtn addTarget:self action:@selector(likeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    }
    
    [cell.shareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
//        dispatch_async(dispatch_get_main_queue(), ^{
            [cell.shareBtn setImage:[[UIImage imageNamed:@"share_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
//        });
    [cell.shareBtn addTarget:self action:@selector(shareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    
    [cell.threedotBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
//        dispatch_async(dispatch_get_main_queue(), ^{
            [cell.threedotBtn setImage:[[UIImage imageNamed:@"option_black_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
//        });
    [cell.threedotBtn addTarget:self action:@selector(morePopUpNew) forControlEvents:UIControlEventTouchUpInside];
    [self increaseViewCount];
    
    //  [cell.viewBtn addTarget:self action:@selector(viewBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    UITapGestureRecognizer *singleTap = [[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(viewBtnTapped:)]autorelease];
    [cell.viewBtn addGestureRecognizer:singleTap];
    
    /*
     #import "ViewController.h"

     @interface ViewController ()

     @end

     @implementation ViewController

     - (void)viewDidLoad {
         [super viewDidLoad];
         
         // Create and set up the UILabel
         UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(50, 100, 300, 50)];
         label.textAlignment = NSTextAlignmentCenter;
         label.numberOfLines = 0;
         
         // Define the text
         NSString *text = @"Hello, World!";
         
         // Create the shadow
         NSShadow *shadow = [[NSShadow alloc] init];
         shadow.shadowColor = [UIColor blackColor];
         shadow.shadowOffset = CGSizeMake(0, 2); // Horizontal and vertical offset
         shadow.shadowBlurRadius = 3.0;
         
         // Create the attributes dictionary
         NSDictionary *attributes = @{
             NSShadowAttributeName: shadow,
             NSFontAttributeName: [UIFont systemFontOfSize:24],
             NSForegroundColorAttributeName: [UIColor blackColor]
         };
         
         // Create the attributed string
         NSAttributedString *attributedText = [[NSAttributedString alloc] initWithString:text attributes:attributes];
         
         // Set the attributed string to the label
         label.attributedText = attributedText;
         
         // Add the label to the view
         [view addSubview:label];
     }

     @end

     */
    
    // Configure the cell with data from your data source
//    });
    return cell;
}
- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    VideoTableViewCell *videoCell = (VideoTableViewCell *)cell;
    
    // Start the video
    [videoCell.avPlayer play];
}

- (void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    VideoTableViewCell *videoCell = (VideoTableViewCell *)cell;
    
    // Pause the video when cell goes offscreen
    [videoCell.avPlayer pause];
}
- (void)stopAllPlayer:(BOOL)isStopAll {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSLog(@"Stop All Player Called:: %d", isStopAll);
    NSLog(@"videoArray.count:: %lu", (unsigned long)videoArray.count);
    for (NSInteger index = 0; index < videoArray.count; index++) {
        NSLog(@"stopped av player2");
        if (index != currentPlayerIndex.row || isStopAll) {
            NSLog(@"stopped av player0");
            for (NSInteger item = 0; item < videoArray.count; item++) {
                NSIndexPath *indexPath = [NSIndexPath indexPathForItem:item inSection:0];
                UITableViewCell *cell = [weakSelf.VideotableView cellForRowAtIndexPath:indexPath];
                
                if ([cell isKindOfClass:[VideoTableViewCell class]]) {
                    NSLog(@"stopped av player1");
                    VideoTableViewCell *storyCell = (VideoTableViewCell *)cell;
                    if (storyCell.avPlayer.rate != 0 && storyCell.avPlayer.error == nil) {
                        [storyCell.avPlayer pause];
                    }
                }
            }
        }
    }
   weakSelf.isStopPlayer = currentPlayerIndex.item;
}

- (void)updateTimer {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    if (weakSelf.isStopPlayer != currentPlayerIndex.row) {
        [self stopAllPlayer:YES];
       weakSelf.isStopPlayer = currentPlayerIndex.row;
    }
    
    NSIndexPath *currentIndexPath = [NSIndexPath indexPathForRow:currentPlayerIndex.row inSection:0];
    VideoTableViewCell *cell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentIndexPath];
   weakSelf.isPlayVideo = YES;
    if (self.isViewLoaded && self.view.window) {
        if (cell.playImageView.isHidden) {
            AVPlayerItemStatus status = cell.avPlayer.currentItem.status;
            if (status != AVPlayerItemStatusFailed) {
               weakSelf.isFailed = NO;
                if (cell.avPlayer.currentItem.status == AVPlayerItemStatusReadyToPlay) {
                    cell.thumbImageView.hidden = YES;
                }
                
                if (weakSelf.isPlayVideo) {
//                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (cell.avPlayer.rate == 0 && cell.avPlayer.error == nil) {
                            [cell reloadProducts];
                            
                            //NSLog(@"PlayerState:: %f", [cell.avPlayer rate]);
                            
                            [cell.avPlayer playImmediatelyAtRate:1.0];
                            
                            [[NSNotificationCenter defaultCenter] addObserverForName:AVPlayerItemDidPlayToEndTimeNotification
                                                                              object:cell.avPlayer.currentItem
                                                                               queue:[NSOperationQueue mainQueue]
                                                                          usingBlock:^(NSNotification * _Nonnull note) {
                                cell.playImageView.hidden = YES;
                                [cell.avPlayer seekToTime:kCMTimeZero];
                                //NSLog(@"end time for you");
                                cell.reloadVideo = @"yes";
                            }];
                        }
//                    });
                }
            } else if (!_isFailed) {
               weakSelf.isFailed = YES;
                //NSLog(@"Player Failed");
                cell.playerLayer = nil;
                cell.avPlayer = nil;
                if (videoArray.count > currentPlayerIndex.row) {
                    //NSLog(@"FAILED");
                }
            }
        } else {
            if (cell.avPlayer.rate == 0 && cell.avPlayer.error == nil) {
                [cell.avPlayer pause];
            }
        }
    } else {
        if (cell.avPlayer.rate == 0 && cell.avPlayer.error == nil) {
            [cell.avPlayer pause];
        }
    }
}
- (void)updateProgressTimer {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    VideoTableViewCell *playerCell = (VideoTableViewCell *)[weakSelf.VideotableView cellForRowAtIndexPath:currentPlayerIndex];
    
    if (playerCell) {
        if (playerCell.avPlayer.currentItem.status == AVPlayerItemStatusReadyToPlay) {
            playerCell.thumbImageView.hidden = YES;
        }
        
        if (self.isViewLoaded && self.view.window) {
            if (playerCell.playImageView.isHidden) {
                if (playerCell.avPlayer.currentItem.status == AVPlayerItemStatusReadyToPlay) {
                    CMTime currentDuration = playerCell.avPlayer.currentItem.currentTime;
                    CMTime duration = playerCell.avPlayer.currentItem.duration;
                    
                    CGFloat currentSeconds = CMTimeGetSeconds(currentDuration);
                    CGFloat totalSeconds = CMTimeGetSeconds(duration);
                    
                    CGFloat progress = (totalSeconds > 0) ? (currentSeconds / totalSeconds) : 0;
                    if (CMTimeGetSeconds(currentDuration) > 0.1) {
                        [playerCell.progressView setProgress:progress animated:NO];
                    }
                    
                }
            }
        }
    }
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    if ([scrollView isKindOfClass:[UITableView class]]) {
        UITableView *tableView = (UITableView *)scrollView;
        
        if (tableView ==weakSelf.VideotableView) {
//            dispatch_async(dispatch_get_main_queue(), ^{
            NSArray *visibleCells = [weakSelf.VideotableView visibleCells];
            
            for (UITableViewCell *cell in visibleCells) {
                NSIndexPath *indexPath = [weakSelf.VideotableView indexPathForCell:cell];
                
                if ([cell isKindOfClass:[VideoTableViewCell class]]) {
                    VideoTableViewCell *cell1 = (VideoTableViewCell *)cell;
                    
                    if ([self checkVisibilityOfCell:cell1 indexPath:indexPath]) {
                        cell1.playImageView.hidden = YES;
                        currentPlayerIndex = indexPath;
                        
                        if (videoArray.count - 1 == currentPlayerIndex.item) {
                           weakSelf.isPlayVideo = YES;
                        } else {
                            // cell1.centerLoader.startAnimating();
                           weakSelf.isPlayVideo = YES;
                            [cell1.avPlayer seekToTime:kCMTimeZero];
                            cell1.reloadVideo = @"no";
                            [cell1 timeProcess];
                            
                            if (indexPath.row == 0) {
                               weakSelf.VideotableView.alwaysBounceVertical = NO;
                            } else {
                               weakSelf.VideotableView.alwaysBounceVertical = NO;
                            }
                        }
                        
                        break;
                    }
                }
            }
//        });
        }
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    if ([scrollView isKindOfClass:[UITableView class]]) {
        UITableView *TabelView = (UITableView *)scrollView;
        if (TabelView ==weakSelf.VideotableView) {
            //NSLog(@"cell for item scroll at");
//            dispatch_async(dispatch_get_main_queue(), ^{
                [self afterloading];
//            });
        }
    }
}
- (void)afterloading {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    NSArray *visibleCells = [weakSelf.VideotableView visibleCells];
    
    for (UITableViewCell *cell in visibleCells) {
        NSIndexPath *index = [weakSelf.VideotableView indexPathForCell:cell];
        
        if (index) {
            if ([cell isKindOfClass:[VideoTableViewCell class]]) {
                VideoTableViewCell *cell1 = (VideoTableViewCell *)cell;
                
                if ([self checkVisibilityOfCell:cell1 indexPath:index]) {
                    currentPlayerIndex = index;
                    //NSLog(@"CurrentItemCheck ->%ld",(long)currentPlayerIndex.item);
                    if ((videoArray.count - 1 == currentPlayerIndex.item)) {
                        if (![fromNav isEqualToString:@""]) {
                            //+1 Load more issue
                            NSInteger offset = videoArray.count + 1;
                            NSString *myoffset = [NSString stringWithFormat:@"%ld", (long)offset];
                            //NSLog(@"count hint loadmore offset:%ld", (long)videoArray.count);
                            
                            if (videoArray.count == 0) {
                                type = @"after";
                                [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:@"20" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
                            } else {
                                if (videoArray.count % 10 == 0) {
                                    //NSLog(@"count hint1 loadmore offset:%ld", (long)videoArray.count);
                                    type = @"after";
                                    [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:@"20" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
                                }
                            }
                        } else {
                            NSInteger offset = videoArray.count;
                            NSString *myoffset = [NSString stringWithFormat:@"%ld", (long)offset];
                            //NSLog(@"count hint loadmore offset:%ld", (long)videoArray.count);
                            
                            if (videoArray.count == 0) {
                                type = @"after";
                                [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:@"20" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
                            } else {
                                if (videoArray.count % 10 == 0) {
                                    //NSLog(@"count hint1 loadmore offset:%ld", (long)videoArray.count);
                                    type = @"after";
                                    [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:@"20" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
                                }
                            }
                        }
                    } else {
                        // Handle the case when currentPlayerIndex.item is not equal to (storyModel.count - 1)
                    }
                }
            }
        }
    }
}

/*
 - (void)afterloading {
 for (UITableViewCell *cell in VideotableView.visibleCells) {
 NSIndexPath *index = [VideotableView indexPathForCell:cell];
 
 if ([cell isKindOfClass:[VideoTableViewCell class]]) {
 VideoTableViewCell *cell1 = (VideoTableViewCell *)cell;
 
 if ([self checkVisibilityOfCell:cell1 indexPath:index]) {
 currentPlayerIndex = index;
 
 if ((videoArray.count - 1) == currentPlayerIndex.item) {
 if (![fromNav isEqualToString:@""]) {
 NSInteger offset = videoArray.count;
 NSString *myoffset = [NSString stringWithFormat:@"%ld", (long)offset];
 NSLog(@"count hint loadmore offset:%ld", (long)videoArray.count);
 
 if (videoArray.count == 0) {
 type = @"after";
 [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:limityes user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
 } else {
 if (videoArray.count % 10 == 0) {
 NSLog(@"count hint1 loadmore offset:%ld", (long)videoArray.count);
 type = @"after";
 [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:limityes user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
 }
 }
 } else {
 NSInteger offset = videoArray.count;
 NSString *myoffset = [NSString stringWithFormat:@"%ld", (long)offset];
 NSLog(@"count hint loadmore offset:%ld", (long)videoArray.count);
 
 if (videoArray.count == 0) {
 type = @"after";
 [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:limityes user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
 } else {
 if (videoArray.count % 10 == 0) {
 NSLog(@"count hint1 loadmore offset:%ld", (long)videoArray.count);
 type = @"after";
 [self apiCallingFunction:apiusername api_password:apipassword offset:myoffset limit:limityes user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] video_id:videoId type:type];
 }
 }
 }
 } else {
 // Handle other cases if needed
 }
 }
 }
 }
 }
 */
- (BOOL)checkVisibilityOfCell:(VideoTableViewCell *)cell indexPath:(NSIndexPath *)indexPath {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    // Compute the frame of the cell
    CGRect cellRect = [weakSelf.VideotableView rectForRowAtIndexPath:indexPath];
    
    // It is visible iff the bounds of the cell are contained wholly in a table view
    BOOL completelyVisible = CGRectContainsRect(weakSelf.VideotableView.bounds, cellRect);
    
    // Update the cell accordingly
    if (completelyVisible) {
        return YES;
    } else {
        return NO;
    }
}





- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    if (is_iPhoneX) {
//        return  delegate.windowHeight-80;
//    }else{
//        return  delegate.windowHeight-20;
//    }
    return tableView.frame.size.height;
}

-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex;
{
    NSLog(@"story lockkkkk:%@",locdetailPageArray);
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    detailSelectedIndex = selectedIndex;
    detailItemsArray = [[[NSMutableArray alloc]initWithCapacity:0]autorelease];
    [detailItemsArray addObjectsFromArray:locdetailPageArray];
    delegate.detailArraySelectedIndex = selectedIndex;
    [delegate.detailPageArray removeAllObjects];
    [delegate.detailPageArray addObjectsFromArray:detailItemsArray];
}
@end

