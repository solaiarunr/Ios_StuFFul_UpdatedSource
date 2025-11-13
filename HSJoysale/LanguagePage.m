//
//  LanguagePage.m
//  HSJoysale
//
//  Created by HitasoftMac2 on 12/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "LanguagePage.h"
@interface LanguagePage ()

@end

@implementation LanguagePage

- (void)viewDidLoad {
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    if (isAboveiOSVersion7)
    {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }

    //Properties
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [LanguageTableView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [LanguageTableView setBackgroundColor:BackGroundColor];
    
    LanguageArray = [[NSMutableArray alloc]initWithCapacity:0];
    [LanguageArray addObject:@"English"];
    [LanguageArray addObject:@"Français"];
    [LanguageArray addObject:@"Deutsch"];
//    [LanguageArray addObject:@"Русский"];
    [LanguageArray addObject:@"Latviešu"];
    [LanguageArray addObject:@"Polski"];
//    [LanguageArray addObject:@"Arabic"];

    
    [LanguageTableView reloadData];
    
    [self barButtonFunction];
    [super viewDidLoad];
    
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - barButtonFunctions

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

       bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

       bottomBorder.backgroundColor = navbor.CGColor;
         [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"language"]];
    [titleLabel setTextColor:BlackTextColor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 54;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [LanguageArray count];
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];

    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    
    UIView * lineviewbottom = [[[UIView alloc]init]autorelease];
    [lineviewbottom setBackgroundColor:BackGroundColor];
    
    
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    UILabel * languageLbl = [[[UILabel alloc]init]autorelease];
    [languageLbl setFrame:CGRectMake(10,0,delegate.windowWidth-20,51)];
    [languageLbl setText:[LanguageArray objectAtIndex:indexPath.row]];
    [languageLbl setBackgroundColor:clearcolor];
    [languageLbl setTextColor:AppTextColor];
    [languageLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [contentview addSubview:languageLbl];
    
    UIImageView *checkiconimg = [[[UIImageView alloc] init] autorelease];
    [checkiconimg setFrame:CGRectMake(delegate.windowWidth-40, 15, 20, 20)];
    if ([delegate.languageSelected isEqualToString:[LanguageArray objectAtIndex:indexPath.row]]) {
        [languageLbl setTextColor:AppThemeColor];
        [checkiconimg setImage:[UIImage imageNamed:@"checkicon.png"]];
        [contentview addSubview:checkiconimg];
    }
    
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth-0,50)];
    [lineviewbottom setFrame:CGRectMake(0,55,delegate.windowWidth,5)];
    //[contentview addSubview:lineviewbottom];
    
    UIView * lineview = [[[UIView alloc]init]autorelease];
    [lineview setBackgroundColor:BackGroundColor];
    [lineview setFrame:CGRectMake(0,50,contentview.frame.size.width,1)];
   // [contentview addSubview:lineview];
    
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    delegate.languageSelected=[LanguageArray objectAtIndex:indexPath.row];
    delegate.langchangeFlag = YES;
    delegate.advancesearchFlag = NO;
    [[NSUserDefaults standardUserDefaults]  setObject:[LanguageArray objectAtIndex:indexPath.row] forKey:@"language"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self languageChangeFunction:[LanguageArray objectAtIndex:indexPath.row]];
    [delegate defaultCategoryParsing];
    if ([delegate.devicetokenArray count]!=0)
    {
        
        
            NSString *refreshedToken = [[FIRInstanceID instanceID] token];
        UIDevice *device = [UIDevice currentDevice];
        NSString  *currentDeviceId = [[device identifierForVendor]UUIDString];
        
        NSLog(@"%@",currentDeviceId);

            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@adddeviceid",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=%@&userid=%@&devicetype=0&deviceToken=%@&devicemode=%@&lang_type=%@",restAuth,currentDeviceId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],refreshedToken,devicemodeValue,[delegate gettingLanguageCode]];
            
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
    else
    {
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@adddeviceid",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&deviceId=aaa&userid=%@&devicetype=0&deviceToken=aaa&devicemode=%@&lang_type=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],devicemodeValue,[delegate gettingLanguageCode]];
        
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

    [delegate.tabViewControllerObj.tabBarController selectTab:0];
}

-(void) languageChangeFunction:(NSString*) language
{
    [delegate.languageDict removeAllObjects];
    NSError *error;
    NSData *languagedata=[NSData dataWithContentsOfFile:[[NSBundle mainBundle]pathForResource:delegate.languageSelected ofType:@"json"]];
    
    [delegate.languageDict addEntriesFromDictionary:[NSJSONSerialization JSONObjectWithData:languagedata options:kNilOptions error:&error]];
    [LanguageTableView reloadData];
   // [self performSelectorOnMainThread:@selector(checkadmindatasapi) withObject:nil waitUntilDone:YES];
//    delegate.search_address = @"WorldWide";
//    delegate.search_lat = 0;
//    delegate.search_lng = 0;
//    
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:@""];
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:@""];
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
//    [delegate.HomeSearchArray replaceObjectAtIndex:0 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:1 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:2 withObject:@"WorldWide"];
//
//    [[NSUserDefaults standardUserDefaults]setObject:delegate.HomeSearchtempArray forKey:@"choosedDataArray"];
//
//    
//    
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:0 withObject:[delegate.HomeSearchArray objectAtIndex:0]];//latitude
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:1 withObject:[delegate.HomeSearchArray objectAtIndex:1]];//longitude
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:2 withObject:[delegate.HomeSearchArray objectAtIndex:2]];//address
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:3 withObject:@""];//distance
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:4 withObject:@""];//postwithin
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:5 withObject:@""];//sortby
//    [delegate.HomeSearchArray replaceObjectAtIndex:9 withObject:@""];
//    [delegate.HomeSearchtempArray replaceObjectAtIndex:6 withObject:@""];
//    NSMutableArray * emptyArray = [[NSMutableArray alloc] init];
//    [delegate.HomeSearchArray replaceObjectAtIndex:10 withObject:emptyArray];
//    [delegate.HomeSearchArray replaceObjectAtIndex:11 withObject:emptyArray];
//
//    [delegate.HomeSearchArray replaceObjectAtIndex:6 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:7 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:13 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:14 withObject:@""];
//    [delegate.HomeSearchArray replaceObjectAtIndex:16 withObject:@""];
//
//    [delegate.HomeDictForCatIDtemp removeAllObjects];

    delegate.langchangeFlag = YES;


 }

-(void)checkadmindatasapi
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@admindatas",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&lang_type=%@",restAuth,[delegate gettingLanguageCode]];
        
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




#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)dealloc {
    [MainView release];
    [LanguageTableView release];
    [super dealloc];
}

@end
