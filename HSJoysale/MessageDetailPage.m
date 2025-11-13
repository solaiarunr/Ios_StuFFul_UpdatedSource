//
//  MessageDetailPage.m
//  HSJoysale
//
//  Created by BTMANI on 11/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//

#import "MessageDetailPage.h"
#import "JSON.h"
#import "BSLoader.h"
#import "Utility.h"
#import "PickLocation.h"
#import <AVFoundation/AVFoundation.h>
#import "SDWebImage/UIImageView+WebCache.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "safetyTips.h"
#import "selectShipping.h"
#import "AddEditAddress.h"
#import "ItemDetailPage.h"
#import "ProfileDetailPage.h"
#import "AddressScrollPage.h"


#define messageMAX_LENGTH 500

@interface NSString (URLEncoding)
//-(NSString *)urlEncodeUsingEncoding:(NSStringEncoding)encoding;
@end

@implementation NSString (URLEncoding)
//-(NSString *)urlEncodeUsingEncoding:(NSStringEncoding)encoding {
//    return (NSString *)CFURLCreateStringByAddingPercentEscapes(NULL,
//                                                               (CFStringRef)self,
//                                                               NULL,
//                                                               (CFStringRef)@"!*'\"();:@&=+$,/?%#[]% ",
//                                                               CFStringConvertNSStringEncodingToEncoding(encoding));
//}
@end

@interface MessageDetailPage ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]


@end

@implementation MessageDetailPage

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark - viewdidload

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    //initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    refreshControl = [[UIRefreshControl alloc]init];
    
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    [[BSLoader sharedInstance] setDefaultCircleSize:10];
    ifUserBlock = NO;
    itemDetailArray = [NSMutableArray new];
    
    
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];

    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];
    

    
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardFrameDidChange:)
                                                 name:UIKeyboardWillChangeFrameNotification object:nil];
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    if (is_iPhoneX) {
        [messageView setFrame:CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth, 50)];
        [chatTableView setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-220)];
        [typingView setFrame:CGRectMake(0,MainView.frame.size.height-160,delegate.windowWidth,25)];

    }
//    [self getChatId];
    
    offerStr = @"pending";
    
    //Variable initialization
    previousString = [[NSMutableArray alloc]initWithCapacity:0];
    getChatMessageArray = [[NSMutableArray alloc]initWithCapacity:0];
    dateFormatter=[[NSDateFormatter alloc]init];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    
    offerProductDetailDict = [[NSMutableDictionary alloc]init];
    
    otherChatDetails = [[NSMutableDictionary alloc]init];
    chatTableFrame = chatTableView.frame;
    oldTableFrame = chatTableView.frame;
    
    beforeSend = NO;
    afterAppendFlag = NO;
    aftersendMsgFlag = YES;
    //Properties
    [typingView setHidden:YES];
    [messageTextField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [messageTextField setText:[delegate.languageDict objectForKey:@"writemessage"]];
    [messageTextField setTextColor:[UIColor lightGrayColor]];
    messageTextField.textContainerInset = UIEdgeInsetsMake(10, 10, 0, 20);
    messageTextField.autocorrectionType = UITextAutocorrectionTypeYes;
    // [messageButton setTitle:[delegate.languageDict objectForKey:@"send"] forState:UIControlStateNormal];
    [messageTextField setFrame:CGRectMake(messageTextField.frame.origin.x+5, messageTextField.frame.origin.y, messageTextField.frame.size.width-55, messageTextField.frame.size.height)];
    [messageTextField setEditable:YES];
    [messageButton setBackgroundColor:AppThemeColor];
    
    [self desginTemplate];
    
    
    [chatTableView addSubview:refreshControl];
    [refreshControl addTarget:self action:@selector(refreshTable) forControlEvents:UIControlEventValueChanged];
    // [messageButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    messageButton.layer.masksToBounds=YES;
    messageButton.layer.cornerRadius=5;
    messageTextField.layer.masksToBounds=YES;
    messageTextField.layer.cornerRadius=7;
    
    
    
    //Functionality
    [previousString addObject:@""];
    
    
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    
    delegate.currentChater = [delegate.receiverdataArray objectAtIndex:7];
    goBackAfterLoad = NO;
    /*
     you can update the resource name of the handshake URL see https://github.com/pkyeck/socket.IO-objc/pull/80
     [socketIO setResourceName:@"whatever"];
     if you want to use https instead of http
     socketIO.useSecure = YES;
     pass cookie(s) to handshake endpoint (e.g. for auth)
     */
    
    //socketIO = [[SocketIO alloc] initWithDelegate:self];
    
    //    NSDictionary *properties = [NSDictionary dictionaryWithObjectsAndKeys:
    //                                chatURL, NSHTTPCookieDomain,
    //                                @"/", NSHTTPCookiePath,
    //                                @"auth", NSHTTPCookieName,
    //                                @"56cdea636acdf132", NSHTTPCookieValue,
    //                                nil];
    //    NSHTTPCookie *cookie = [NSHTTPCookie cookieWithProperties:properties];
    //    NSArray *cookies = [NSArray arrayWithObjects:cookie, nil];
    //    socketIO.cookies = cookies;
    //    [socketIO connectToHost:chatURL onPort:8080];
    //socketIO.useSecure = YES;
    //[self performSelectorOnMainThread:@selector(reconnect) withObject:nil waitUntilDone:YES];
    NSURL* url = [[NSURL alloc] initWithString:chatURL];
    SocketManager* manager = [[SocketManager alloc] initWithSocketURL:url config:@{@"log": @YES, @"compress": @YES}];
    socket = manager.defaultSocket;
    
    
    
    [socket on:@"messageTyping" callback:^(NSArray* data, SocketAckEmitter* ack) {
        [self receiveTypingEvent:data];
    }];
    [socket on:@"message" callback:^(NSArray* data, SocketAckEmitter* ack) {
        [self receiveMessageEvent:data];
    }];
    [socket connect];
    
    [socket on:@"connect" callback:^(NSArray* data, SocketAckEmitter* ack) {
        NSLog(@"socket connected");
        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"joinid"];
        NSMutableArray *joinArray = [[NSMutableArray alloc]init];
        [joinArray addObject:dict];
        //[[joinArray objectAtIndex:0] setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"joinid"];
        [socket emit:@"join" with:joinArray];
    }];
    
    
    // connect to the socket.io server that is running locally at port 3000
    
    
    
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [messageTextField setTextAlignment:NSTextAlignmentRight];
        [messageButton setFrame:CGRectMake(10, messageButton.frame.origin.y, messageButton.frame.size.width, messageButton.frame.size.height)];
        [messageTextField setFrame:CGRectMake(messageButton.frame.size.width+18, messageTextField.frame.origin.y, messageTextField.frame.size.width, messageTextField.frame.size.height)];
    }
    
    //Function Call

    [self barButtonFunction];
    [self settingFrameToSubviews];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
}

-(void)desginTemplate
{
    
    templateScrollview = [[UIScrollView alloc]init];
    [templateScrollview setBackgroundColor:[UIColor clearColor]];
    templateScrollview.showsVerticalScrollIndicator =NO;
    templateScrollview.showsHorizontalScrollIndicator =NO;
    
    [templateScrollview setFrame:CGRectMake(0, messageView.frame.origin.y-50, delegate.windowWidth, 50)];
    
    CGRect btnFrame;
    for(int i=0;i<[delegate.chat_template count];i++)
    {
        UIButton * templateBtn = [[UIButton alloc]init];
        [templateBtn setTitle:[[delegate.chat_template objectAtIndex:i]objectForKey:@"name"] forState:UIControlStateNormal];
        [templateBtn setBackgroundColor:AppThemeColor];
        [templateBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:15]];
        [templateBtn setTitleColor:whitecolor forState:UIControlStateNormal];
        if (i==0)
        {
            [templateBtn setFrame:CGRectMake(10, 5, templateBtn.titleLabel.intrinsicContentSize.width+20, 35)];
        }
        else
        {
            [templateBtn setFrame:CGRectMake(btnFrame.origin.x+btnFrame.size.width+10, 5, templateBtn.titleLabel.intrinsicContentSize.width+20, 35)];
        }
        [templateBtn.layer setCornerRadius:3.0];
        btnFrame = templateBtn.frame;
        [templateBtn setTag:i];
        [templateBtn addTarget:self action:@selector(templateBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
        [templateScrollview addSubview:templateBtn];
        [templateScrollview setContentSize:CGSizeMake(btnFrame.size.width+btnFrame.origin.x+10, 0)];
        
    }
    templateScrollview.showsVerticalScrollIndicator= NO;
    [self.view addSubview:templateScrollview];
}


-(void)templateBtnTapped:(id)sender
{
    @try {
        dispatch_async(dispatch_get_main_queue(), ^{
            int index = (int)[sender tag];
            {
                NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
                NSMutableDictionary *dict = [NSMutableDictionary dictionary];
//                NSDate * currentDate = [NSDate date];
                time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
                
                [messagedict setObject:[[delegate.chat_template objectAtIndex:index]objectForKey:@"name"] forKey:@"message"];
                [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
                [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
                //            [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
                [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
                
                [messagedict setObject:@"normal" forKey:@"type"];
                [messagedict setObject:@"1" forKey:@"messageContent"];
                [messagedict setObject:@"" forKey:@"lat"];
                [messagedict setObject:@"" forKey:@"lon"];
                [messagedict setObject:@"" forKey:@"view_url"];
                
                [dict setObject:messagedict forKey:@"message"];
                [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
                [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
                [dict setObject:@"0" forKey:@"offerId"];
                
                NSMutableArray *msgArray = [[NSMutableArray alloc]init];
                [msgArray addObject:dict];
                [socket emit:@"message" with:msgArray];
                [self sendappendingData:dict];
                
                //chat with seller
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate = @"";
                if([[delegate.receiverdataArray objectAtIndex:3] isEqualToString:@"item"])
                {
                    if(!aboutMsg)
                    {
                        userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%@&source_id=0&current_latitude=&current_longitude=&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],[messagedict objectForKey:@"message"],[NSString stringWithFormat:@"%ld",unixTime]];
                    }
                    else
                    {
                        aboutMsg = NO;
                        userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%ld&source_id=%@&current_latitude=&current_longitude=&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],[messagedict objectForKey:@"message"],unixTime,[delegate.receiverdataArray objectAtIndex:4]];
                    }
                }
                else
                {
                    userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%ld&source_id=0&current_latitude=&current_longitude=&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],[messagedict objectForKey:@"message"],unixTime];
                    
                }
                messageTextField.text = @"";
                [messageTextField setText:[delegate.languageDict objectForKey:@"writemessage"]];
                [messageTextField setTextColor:[UIColor lightGrayColor]];
                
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
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                    }
                }];
                [dataTask resume];
            }
        });
    } @catch (NSException *exception) {
        
    } @finally {
        
    }
    
    
    
    
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self setNeedsStatusBarAppearanceUpdate];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [super viewWillAppear:YES];
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    }

}


#pragma mark  setFrame to Views

-(void) settingFrameToSubviews
{
    // [typingLabel setText:[NSString stringWithFormat:@"%@ %@",[delegate.receiverdataArray objectAtIndex:7],[delegate.languageDict objectForKey:@"is_typing"]]];
    
    BSLoadingView*Dotloader=[[BSLoader sharedInstance] showLoaderInframe:CGRectMake((typingView.frame.size.width/2)-25, 0, 50, 25)];
    
    [typingView addSubview:Dotloader];
    
    [NSTimer scheduledTimerWithTimeInterval:5.0 repeats:NO block:^(NSTimer * _Nonnull timer) {
        
        [[BSLoader sharedInstance] hideLoader:Dotloader];
    }];
    
    UIView *iconView = [[UIView alloc] init];
    [iconView setFrame:CGRectMake(messageTextField.frame.origin.x+messageTextField.frame.size.width-20, messageTextField.frame.origin.y, 70, messageTextField.frame.size.height)];
    [iconView setBackgroundColor:[UIColor whiteColor]];
    iconView.layer.cornerRadius=7;
    [messageView addSubview:iconView];
    
    UIButton *addImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [addImgBtn setBackgroundColor:clearcolor];
    [addImgBtn setFrame:CGRectMake(0,5,40,40)];
    addImgBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [addImgBtn setImage:[UIImage imageNamed:@"Insert_Img.png"] forState:UIControlStateNormal];
    [addImgBtn setImage:[UIImage imageNamed:@"Insert_Img.png"] forState:UIControlStateHighlighted];
    [addImgBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [addImgBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [addImgBtn addTarget:self action:@selector(addImgBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [iconView addSubview:addImgBtn];
    
    UIButton *locationShareBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [locationShareBtn setBackgroundColor:clearcolor];
    [locationShareBtn setFrame:CGRectMake(addImgBtn.frame.size.width-10,5,40,40)];
    locationShareBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [locationShareBtn setImage:[UIImage imageNamed:@"location_share.png"] forState:UIControlStateNormal];
    [locationShareBtn setImage:[UIImage imageNamed:@"location_share.png"] forState:UIControlStateHighlighted];
    [locationShareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [locationShareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [locationShareBtn addTarget:self action:@selector(locationShareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [iconView addSubview:locationShareBtn];
    
}


#pragma mark - Navigation Items

-(void) barButtonFunction
{
    leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    
    ImgChatFlag = NO;
    LocationShareFlag = NO;
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UIImageView * UserImage = [[[UIImageView alloc] init] autorelease];
    [UserImage setBackgroundColor:clearcolor];
    [UserImage sd_setImageWithURL:[NSURL URLWithString:[delegate.receiverdataArray objectAtIndex:2]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [UserImage setFrame:CGRectMake(45+[HSUtility adjustablePadding], 2.5, 35, 35)];
    [UserImage setContentMode:UIViewContentModeScaleAspectFill];
    UserImage.layer.masksToBounds=YES;
    UserImage.layer.cornerRadius=17.5;
    [leftNaviNaviButtonView addSubview:UserImage];
    [UserImage setTag:[[delegate.receiverdataArray objectAtIndex:0] intValue]];
    
    UIButton *userBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [userBtn setFrame:CGRectMake(45+[HSUtility adjustablePadding], 2.5, 35, 35)];
    [userBtn addTarget:self action:@selector(userPicBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:userBtn];
    
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.receiverdataArray objectAtIndex:7]];
    [UserName setTextColor:[UIColor blackColor]];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(95+[HSUtility adjustablePadding],5,delegate.windowWidth-110,34)];
    [UserName setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:UserName];
    
//    if(delegate.latlongFlag)
//    {
//        delegate.latlongFlag=NO;
//        LocationShareFlag = YES;
//        [self performSelectorOnMainThread:@selector(renderSnapshotForLocation) withObject:nil waitUntilDone:YES];
//    }
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-45,12,30,20)];
    [moreBtn addTarget:self action:@selector(MoreBtnPopupNew:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"option_black.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:moreBtn];
    
    callBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [callBtn setFrame:CGRectMake(delegate.windowWidth-75,12,20,20)];
    [callBtn addTarget:self action:@selector(makeCall) forControlEvents:UIControlEventTouchUpInside];
    [callBtn setImage:[UIImage imageNamed:@"carrier_call.png"] forState:UIControlStateNormal];
    [callBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [leftNaviNaviButtonView addSubview:callBtn];
    callBtn.hidden = TRUE;

    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

-(void)makeCall{
    if (ifUserBlock) {
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"message"]
                                     message:blockNameLbl.text preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* noBtn = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    //Handle your yes please button action here
                                }
                                ];
        [alert addAction:noBtn];
        [self presentViewController:alert animated:YES completion:nil];
    }else{
        NSString *mobileNo = [[[NSUserDefaults standardUserDefaults] objectForKey:@"msg_call_no"] stringByReplacingOccurrencesOfString:@" " withString:@""];

    NSString *phoneNum = [@"telprompt://+" stringByAppendingString:mobileNo];
//        NSString *phoneNum = @"telprompt://+919597121763";

    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:phoneNum] options:@{} completionHandler:nil];
    }
}

-(void) MoreBtnPopupNew:(id)sender
{
    

    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"safety_tips"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self performSelectorOnMainThread:@selector(safetyBtnTapped:) withObject:nil waitUntilDone:YES];
            [self.view endEditing:YES];
    }]];
//    if([[otherChatDetails objectForKey:@"block"]isEqualToString:@"false"]){
    
    if([[otherChatDetails objectForKey:@"blocked_by_me"]isEqualToString:@"true"]){
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"unblock_user"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self performSelectorOnMainThread:@selector(userUnBlockBtnTapped:) withObject:nil waitUntilDone:YES];
            [self.view endEditing:YES];
        }]];
        
    }else if([[otherChatDetails objectForKey:@"block"]isEqualToString:@"false"])
    {
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"block_user"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self performSelectorOnMainThread:@selector(userBlockBtnTapped:) withObject:nil waitUntilDone:YES];
            [self.view endEditing:YES];
        }]];
    }

//    }
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
    
}

-(void)safetyBtnTapped:(id)sender
{
    [self closePopup];
    [self startLoadig];
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@SafetyTips",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@",restAuth];
    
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

                    safetyTips * helpDetailPageObj = [[safetyTips alloc]initWithNibName:@"safetyTips" bundle:nil];
                    [helpDetailPageObj loadcontent:[responseDictionary objectForKey:@"message"]];
                    [self.navigationController pushViewController:helpDetailPageObj animated:YES];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(void)userBlockBtnTapped:(id)sender
{
    [self closePopup];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"message"]
                                     message:[delegate.languageDict objectForKey:@"block_msg"]preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"block"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action)
                                    {
                                        [self startLoadig];
                                        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                                        NSString *urlString = [NSString stringWithFormat:@"%@chataction",restSiteURL];
                                        NSURL *url = [NSURL URLWithString:urlString];
                                        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&action_id=%@&action_value=block",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0]];
                                        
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
                                                NSLog(@"block details %@",responseDictionary);

                                                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                                                {
                                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                        delegate.currentChater = @"";
                                                        goBackAfterLoad = YES;
                                                        //[socketIO disconnect];
                                                        //[socketIO disconnectForced];
                                                        [self.navigationController popViewControllerAnimated:YES];
                                                    });
                                                    
                                                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                                    [HSUtility adminDisable];
                                                }
                                                else
                                                {
                                                    dispatch_async(dispatch_get_main_queue(), ^{
                                                        [self stopLoading];
                                                    });
                                                }
                                            }
                                        }];
                                        [dataTask resume];
                                    }
                                    ];
        [alert addAction:yesButton];
        
        UIAlertAction* noBtn = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    //Handle your yes please button action here
                                }
                                ];
        [alert addAction:noBtn];
        [self presentViewController:alert animated:YES completion:nil];
    });
    
}


-(void)userUnBlockBtnTapped:(id)sender
{
    [self closePopup];
    [self startLoadig];
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@chataction",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&action_id=%@&action_value=unblock",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0]];
    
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
                    ifUserBlock = NO;
                    [blockView setHidden:YES];
                    [templateScrollview setHidden:NO];
                    [messageView setHidden:NO];
                    chatTableView.frame = oldTableFrame;
                    [otherChatDetails setObject:@"false" forKey:@"block"];
                    [otherChatDetails setObject:@"false" forKey:@"blocked_by_me"];
                    [self stopLoading];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self stopLoading];
                });
            }
        }
    }];
    [dataTask resume];
    
    
    
    
}


-(void)closePopup
{
    
    [self.popup hideAnimated:TRUE];
}


- (void)renderSnapshotForLocation:(CGFloat )lat lng:(CGFloat)lng
{
    [self sendLocationToSocket:lat lng:lng];
    NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
    
    NSString *latEiffelTower = [NSString stringWithFormat:@"%f",lat];
    
    NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",lng];
    [messagedetaildict setObject:latEiffelTower forKey:@"latitude"];
    [messagedetaildict setObject:lngEiffelTower forKey:@"longitude"];
    
    NSMutableDictionary *dict = [NSMutableDictionary new];
    [dict setObject:messagedetaildict forKey:@"message"];
    [dict setObject:@"share_location" forKey:@"type"];
    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"receiver"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"sender"];
    [getChatMessageArray addObject:dict];
    [chatTableView reloadData];
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
    if (LocationShareFlag)
    {
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=share_location&message=&created_date=%ld&source_id=0&current_latitude=%@&current_longitude=%@&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],unixTime, [NSString stringWithFormat:@"%f",lat],[NSString stringWithFormat:@"%f",lng]];
        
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
}
-(void)sendLocationToSocket:(CGFloat )lat lng:(CGFloat)lng
{
    NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    [messagedetaildict setObject:@"" forKey:@"message"];
    
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
    
    NSString *latEiffelTower = [NSString stringWithFormat:@"%f",lat];
    
    NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",lng];
    [messagedetaildict setObject:@"share_location" forKey:@"type"];
    [messagedetaildict setObject:latEiffelTower forKey:@"lat"];
    [messagedetaildict setObject:lngEiffelTower forKey:@"lon"];
    [messagedetaildict setObject:@"" forKey:@"view_url"];
    [messagedetaildict setObject:@"3" forKey:@"messageContent"];
    
    
    NSMutableDictionary *dict = [NSMutableDictionary new];
    [dict setObject:messagedetaildict forKey:@"message"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    [dict setObject:@"0" forKey:@"offerId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:dict];
    [socket emit:@"message" with:msgArray];
    
    
    
    
}
#pragma mark ButtonAction

-(void) backBtnClicked
{
    delegate.currentChater = @"";
    goBackAfterLoad = YES;
    [socket off:@"messageTyping"];
    [socket off:@"message"];
    [socket disconnect];
    [self.navigationController popViewControllerAnimated:YES];
    NSLog(@"beforenavi");
    //
}

-(void) userPicBtnClicked
{
    ProfileDetailPage * profilePageObj = [[ProfileDetailPage alloc]init];
    [profilePageObj loadingUserDetails:otherUserID];
    [self.navigationController pushViewController:profilePageObj animated:NO];
    //
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}



#pragma mark - Send request

#pragma mark load Previous data
- (void)refreshTable
{
    refreshTableFlag = YES;
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=%@&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0],[NSString stringWithFormat:@"%d",(int)[getChatMessageArray count]]];
    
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
                NSMutableArray * newchatdataArray = [[NSMutableArray alloc]init];
                [newchatdataArray addObjectsFromArray:getChatMessageArray];
                [getChatMessageArray removeAllObjects];
                [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
                if(aftersendMsgFlag){
                    aftersendMsgFlag=NO;
                }else{
                    if(![getChatMessageArray containsObject:newchatdataArray])
                    {
                        [getChatMessageArray addObjectsFromArray:newchatdataArray];
                    }
                    
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chatTableView reloadData];
                });
                if (!refreshTableFlag) {
                    if ([getChatMessageArray count]>0)
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                            [refreshControl endRefreshing];
                            
                        });
                    }
                }else{
                    if ([getChatMessageArray count]>0)
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
//                            int value = ([getChatMessageArray count]/20)-1;
//                            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-(20*value) inSection:0];
                            // [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                            [refreshControl endRefreshing];
                            
                        });
                    }
                }
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            else
            {
                [refreshControl endRefreshing];
                
                if(goBackAfterLoad){
                    //        [self.navigationController popViewControllerAnimated:YES];
                }
                if(afterAppendFlag){
                    afterAppendFlag = NO;
                }if(aftersendMsgFlag){
                    aftersendMsgFlag=NO;
                }
            }
        }
    }];
    [dataTask resume];
}

#pragma mark  GetChat Parsing

-(void) getChatMessage:(NSMutableArray*)chatMessageArray  index:(int)index pageFrom:(NSString *)pagefrom;
{
    NSLog(@" chatIDValue in msg api %@",chatIDValue);

    refreshTableFlag = NO;
    chatUserDetails = [[NSMutableArray alloc]initWithCapacity:0];
    viewType = pagefrom;
    if ([pagefrom isEqualToString:@"item"])
    {
        aboutMsg = YES;
    }
    else
    {
        aboutMsg = NO;
    }
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    if([pagefrom isEqualToString:@"message"])
    {
        [chatUserDetails addObject:[chatMessageArray objectAtIndex:index]];
        userUpdate = [NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[chatMessageArray objectAtIndex:index]objectForKey:@"user_id"]];
        otherUserID = [[chatMessageArray objectAtIndex:index]objectForKey:@"user_id"];
    }else{
        [chatUserDetails addObjectsFromArray:chatMessageArray];
        userUpdate = [NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatMessageArray objectAtIndex:0],[chatMessageArray objectAtIndex:4]];
        otherUserID = [chatMessageArray objectAtIndex:0];
    }
    
    NSLog(@"MSG PARAMS %@",userUpdate);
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
            NSLog(@"Msg details %@",responseDictionary);

            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                NSMutableArray * newchatdataArray = [[NSMutableArray alloc]init];
                [newchatdataArray addObjectsFromArray:getChatMessageArray];
                [otherChatDetails removeAllObjects];
                [otherChatDetails addEntriesFromDictionary:responseDictionary];
                if([[otherChatDetails objectForKey:@"block"]isEqualToString:@"true"]||[[otherChatDetails objectForKey:@"blocked_by_me"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        chatTableFrame.origin.y =30;
                        if (is_iPhoneX) {
                            chatTableFrame.size.height = delegate.windowHeight-120;
                        }else{
                            chatTableFrame.size.height = delegate.windowHeight-100;
                        }
                        chatTableView.frame = chatTableFrame;
                        ifUserBlock = YES;
                        blockView = [[UIView alloc]init];
                        [blockView setFrame:CGRectMake(0, 0, delegate.windowWidth, 40)];
                        [blockView setBackgroundColor:filterHeadercolor];
                        [self.view addSubview:blockView];
                        
                        blockNameLbl = [[UILabel alloc]init];
                        [blockNameLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
                        [blockNameLbl setTextColor:[UIColor whiteColor]];
                        [blockNameLbl setTextAlignment:NSTextAlignmentCenter];
                        [blockNameLbl setBackgroundColor:[UIColor clearColor]];
                        [blockView addSubview:blockNameLbl];
                        
                        [templateScrollview setHidden:YES];
                        [messageView setHidden:YES];
                        
                        if ([[otherChatDetails objectForKey:@"blocked_by_me"]isEqualToString:@"true"]) {
                            [blockNameLbl setText:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"you_block"],[delegate.receiverdataArray objectAtIndex:7]]];
                        }
                        else
                        {
                            [blockNameLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"other_block"]]];
                        }
                        [blockNameLbl setFrame:CGRectMake((delegate.windowWidth-blockNameLbl.intrinsicContentSize.width)/2, 10, blockNameLbl.intrinsicContentSize.width, 20)];
                        
                        UIImageView *blockImg = [[UIImageView alloc]init];
                        [blockImg setFrame:CGRectMake(blockNameLbl.frame.origin.x-30, 10, 20, 20)];
                        [blockImg setImage:[UIImage imageNamed:@"block.png"]];
                        [blockView addSubview:blockImg];
                        
                    });
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [templateScrollview setHidden:NO];
                        [messageView setHidden:NO];
                    });
                }
                [getChatMessageArray removeAllObjects];
                [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
                if(aftersendMsgFlag){
                    aftersendMsgFlag=NO;
                }else{
                    if(![getChatMessageArray containsObject:newchatdataArray])
                    {
                        [getChatMessageArray addObjectsFromArray:newchatdataArray];
                    }
                    
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chatTableView reloadData];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    
                    if (!refreshTableFlag) {
                        if ([getChatMessageArray count]>0)
                        {
                            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                        }
                    }else{
                        if(refreshTableFlag){
                            if ([getChatMessageArray count]>0)
                            {
                                NSUInteger value = ([getChatMessageArray count]/20)-1;
                                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-(20*value) inSection:0];
                                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                            }
                        }
                    }
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                dispatch_async(dispatch_get_main_queue(), ^{

                [otherChatDetails removeAllObjects];
                [otherChatDetails addEntriesFromDictionary:responseDictionary];
           
                [refreshControl endRefreshing];
                
                if(goBackAfterLoad){
                    //        [self.navigationController popViewControllerAnimated:YES];
                }
                if(afterAppendFlag){
                    afterAppendFlag = NO;
                }if(aftersendMsgFlag){
                    aftersendMsgFlag=NO;
                }
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                });
                
            }else{
//                NSMutableDictionary * dict = [[NSMutableDictionary alloc] init];
//                [dict setValue:@"false" forKey:@"block"];
//                [dict setValue:@"false" forKey:@"blocked_by_me"];
//                [otherChatDetails addEntriesFromDictionary:dict];
            }
                
            [self getReceiverDetails:otherUserID];
        }
    }];
    [dataTask resume];
    
}

-(void) getMessageDetails
{
    aftersendMsgFlag =YES;
    //     [getChatMessageArray removeAllObjects];
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate ;
    
    if ([[delegate.receiverdataArray objectAtIndex:3]isEqualToString:@"message"])
    {
        userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=0&limit=%@",restSiteURL,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0],[NSString stringWithFormat:@"%d",(int)[getChatMessageArray count]]];
    }else
    {
        userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=%@&offset=0&limit=%@",restSiteURL,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0],[delegate.receiverdataArray objectAtIndex:4],[NSString stringWithFormat:@"%d",(int)[getChatMessageArray count]]];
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
                NSMutableArray * newchatdataArray = [[NSMutableArray alloc]init];
                [newchatdataArray addObjectsFromArray:getChatMessageArray];
                [getChatMessageArray removeAllObjects];
                [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
                if(aftersendMsgFlag){
                    aftersendMsgFlag=NO;
                }else{
                    if(![getChatMessageArray containsObject:newchatdataArray])
                    {
                        [getChatMessageArray addObjectsFromArray:newchatdataArray];
                    }
                    
                }
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chatTableView reloadData];
                    if (!refreshTableFlag) {
                        if ([getChatMessageArray count]>0)
                        {
                            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                        }
                    }else{
                        if(refreshTableFlag){
                            if ([getChatMessageArray count]>0)
                            {
                                NSUInteger value = ([getChatMessageArray count]/20)-1;
                                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-(20*value) inSection:0];
                                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                            }
                        }
                    }
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            else
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [refreshControl endRefreshing];
                    
                    if(goBackAfterLoad){
                        //        [self.navigationController popViewControllerAnimated:YES];
                    }
                    if(afterAppendFlag){
                        afterAppendFlag = NO;
                    }if(aftersendMsgFlag){
                        aftersendMsgFlag=NO;
                    }
                });
            }
        }
    }];
    [dataTask resume];
    
}

-(void) getChatId:(NSMutableArray*)chatMessageArray index:(int)index pageFrom:(NSString *)pagefrom{
    
    chatIDValue = [[NSMutableArray alloc]init];

    if([pagefrom isEqualToString:@"message"])
    {
        [chatUserDetails addObject:[chatMessageArray objectAtIndex:index]];
        otherUserID = [[chatMessageArray objectAtIndex:index]objectForKey:@"user_id"];
    }else{
        [chatUserDetails addObjectsFromArray:chatMessageArray];
        otherUserID = [chatMessageArray objectAtIndex:0];
    }
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],otherUserID];
    NSLog(@" getchatid params %@",userUpdate);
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
            NSLog(@" getchatid responseDictionary %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"]){
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chatIDValue removeAllObjects];
                    [chatIDValue addObject:[responseDictionary objectForKey:@"chat_id"]];
                    [self getChatMessage:chatMessageArray index:index pageFrom:pagefrom];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}


#pragma mark - Button Action

#pragma mark  Send Message

-(void)messageBtnTapped:(id)sender
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    
    //send first, User untyped--> user typing hide on otherside
    
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    [messagedict setObject:@"untype" forKey:@"message"];
    [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    NSMutableArray *eventArray = [[NSMutableArray alloc]init];
    [eventArray addObject:messagedict];
    [socket emit:@"messageTyping" with:eventArray];
    
    //Before send > check validation
    
    NSString * strResult = [messageTextField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    if (messageTextField.text.length!=0 && messageTextField.textColor!=[UIColor lightGrayColor] && strResult.length!=0)
    {
        if(messageTextField.text.length<500)
        {
            NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
//            NSDate * currentDate = [NSDate date];
            time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
            
            [messagedict setObject:messageTextField.text forKey:@"message"];
            [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
            [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
            //            [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
            [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
            if(aboutMsg)
            {
                [messagedict setObject:@"about" forKey:@"type"];
            }
            else
            {
                [messagedict setObject:@"normal" forKey:@"type"];
            }
            [messagedict setObject:@"1" forKey:@"messageContent"];
            [messagedict setObject:@"" forKey:@"lat"];
            [messagedict setObject:@"" forKey:@"lon"];
            [messagedict setObject:@"" forKey:@"view_url"];
            
            
            
            [dict setObject:messagedict forKey:@"message"];
            [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
            [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
            
            
            [dict setObject:@"0" forKey:@"offerId"];
            NSMutableArray * msgArray = [[NSMutableArray alloc]init];
            [msgArray addObject:dict];
            [socket emit:@"message" with:msgArray];
            
            [self sendappendingData:dict];
            
            NSLog(@"%@",dict);
            
            
            //chat with seller
            
            
            
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate = @"";
            if(aboutMsg)
            {
                userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%ld&source_id=%@&current_latitude=&current_longitude=&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],[messagedict objectForKey:@"message"],unixTime,[delegate.receiverdataArray objectAtIndex:4]];
                aboutMsg = NO;
            }
            else
            {
                userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%ld&source_id=0&current_latitude=&current_longitude=&image_url=&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],[messagedict objectForKey:@"message"],unixTime];
                
            }
            messageTextField.text = @"";
            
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
                    else
                    {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alertHeader"] message:[responseDictionary objectForKey:@"message"] preferredStyle: UIAlertControllerStyleAlert];
                            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                                  style: UIAlertActionStyleDestructive
                                                                                handler: ^(UIAlertAction *action) {
                                                                                    delegate.currentChater = @"";
                                                                                    goBackAfterLoad = YES;
                                                                                    //[socketIO disconnect];
                                                                                    //[socketIO disconnectForced];
                                                                                    [self.navigationController popViewControllerAnimated:YES];
                                                                                }];
                            [controller addAction: alertAction];
                            [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
                        });
                    }
                }
            }];
            [dataTask resume];
        }
        else//Message length is greater than 500 letters
        {
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[delegate.languageDict objectForKey:@"Message length is greate that 500 letters"] preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  style: UIAlertActionStyleDestructive
                                                                handler: ^(UIAlertAction *action) {
                                                                }];
            [controller addAction: alertAction];
            [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
        }
    }
    else
    {
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[delegate.languageDict objectForKey:@"Please enter some message"] preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                              style: UIAlertActionStyleDestructive
                                                            handler: ^(UIAlertAction *action) {
                                                            }];
        [controller addAction: alertAction];
        [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
    }
}

#pragma  mark - send and receive data appened

-(void) sendappendingData:(NSMutableDictionary*) response
{
    NSString * receiverString =[response objectForKey:@"senderId"];
    NSString * senderString =[response objectForKey:@"receiverId"];
    NSString * chattimeStr = @"";
    NSArray * datedataArray = [[[response objectForKey:@"message"]objectForKey:@"chatTime"]componentsSeparatedByString:@" "];
    
    if ([datedataArray count]==3)
    {
        chattimeStr = [NSString stringWithFormat:@"%d-%@-%@",(int)[[datedataArray objectAtIndex:1]intValue],[datedataArray objectAtIndex:0],[datedataArray objectAtIndex:2]];
    }
    else
    {
        chattimeStr = [[response objectForKey:@"message"]objectForKey:@"chatTime"];
    }
    time_t timeInSeconds = [[NSDate date] timeIntervalSince1970];
    
    NSMutableDictionary * messageDict = [[NSMutableDictionary alloc]init];
    [messageDict addEntriesFromDictionary:[response objectForKey:@"message"]];
    //    [messageDict setObject:chattimeStr forKey:@"chatTime"];
    [messageDict setObject:[NSString stringWithFormat:@"%ld",timeInSeconds] forKey:@"chatTime"];
    [response setObject:messageDict forKey:@"message"];
    [response setObject:receiverString forKey:@"receiver"];
    [response setObject:senderString forKey:@"sender"];
    if(!aboutMsg)
    {
        [response setObject:@"normal" forKey:@"type"];
    }
    else{
        //For Item page
        [response setObject:@"about" forKey:@"type"];
        [response setObject:[delegate.receiverdataArray objectAtIndex:4] forKey:@"item_id"];
        [response setObject:[delegate.receiverdataArray objectAtIndex:5] forKey:@"item_image"];
        [response setObject:[delegate attributestringtostring:[delegate.receiverdataArray objectAtIndex:6]] forKey:@"item_title"];
    }
    [getChatMessageArray addObject:response];
    [chatTableView reloadData];
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
}

-(void) appendingData:(NSMutableArray*) dataArray
{
    NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
    [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
    NSString * receiverString =[response objectForKey:@"sender"];
    NSString * senderString =[response objectForKey:@"receiver"];
    NSString * chattimeStr = @"";
    /* NSArray * datedataArray = [[[response objectForKey:@"message"]objectForKey:@"chatTime"]componentsSeparatedByString:@" "];
     if ([datedataArray count]==3)
     {
     chattimeStr = [NSString stringWithFormat:@"%d-%@-%@",(int)[[datedataArray objectAtIndex:1]intValue],[datedataArray objectAtIndex:0],[datedataArray objectAtIndex:2]];
     }
     else
     {
     chattimeStr = [[response objectForKey:@"message"]objectForKey:@"chatTime"];
     }*/
    chattimeStr = [[response objectForKey:@"message"]objectForKey:@"chatTime"];
    
    NSMutableDictionary * messageDict = [[NSMutableDictionary alloc]init];
    [messageDict addEntriesFromDictionary:[response objectForKey:@"message"]];
    [messageDict setObject:chattimeStr forKey:@"chatTime"];
    [response setObject:receiverString forKey:@"receiver"];
    [response setObject:senderString forKey:@"sender"];
    if ([[response objectForKey:@"message"]objectForKey:@"message"] != nil) {
        [response setObject:@"normal" forKey:@"type"];
    }
    else{
        [response setObject:@"image" forKey:@"type"];
    }
    [response setObject:messageDict forKey:@"message"];
    [getChatMessageArray addObject:response ];
    [chatTableView reloadData];
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        if (![viewType isEqualToString:@"item"]) {
            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        }
    }
    if(!afterAppendFlag){
        afterAppendFlag=YES;
        if ([[delegate.receiverdataArray objectAtIndex:3]isEqualToString:@"message"])
        {
            //[proxy getchat:apiusername :apipassword :[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] :[delegate.receiverdataArray objectAtIndex:0] :@"normal" :@"0" :0 :@"0"];
        }
        else
        {
            //[proxy getchat:apiusername :apipassword :[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] :[delegate.receiverdataArray objectAtIndex:0] :@"normal" :[delegate.receiverdataArray objectAtIndex:4] :0 :@"0"];
        }
        
        //        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        //        NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
        //        NSURL *url = [NSURL URLWithString:urlString];
        //        NSString *userUpdate ;
        //        if(!afterAppendFlag)
        //        {
        //            afterAppendFlag=YES;
        //            if ([[delegate.receiverdataArray objectAtIndex:3]isEqualToString:@"message"])
        //            {
        //                userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=%@&limit=20",restSiteURL,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0],[NSString stringWithFormat:@"%d",(int)[getChatMessageArray count]]];
        //            }
        //            else
        //            {
        //                userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=%@&limit=20",restSiteURL,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0],[NSString stringWithFormat:@"%d",(int)[getChatMessageArray count]]];
        //
        //            }
        //
        //        }
        //        //create the Method "GET" or "POST"
        //        [urlRequest setHTTPMethod:@"POST"];
        //        [urlRequest setURL:url];
        //        //Convert the String to Data
        //        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        //
        //        //Apply the data to the body
        //        [urlRequest setHTTPBody:data1];
        //
        //        NSURLSession *session = [NSURLSession sharedSession];
        //        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        //            if(data!=nil){
        //                NSError *parseError = nil;
        //                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        //                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
        //                {
        //                    NSMutableArray * newchatdataArray = [[NSMutableArray alloc]init];
        //                    [newchatdataArray addObjectsFromArray:getChatMessageArray];
        //                    [getChatMessageArray removeAllObjects];
        //                    [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
        //                    if(aftersendMsgFlag){
        //                        aftersendMsgFlag=NO;
        //                    }else{
        //                        if(![getChatMessageArray containsObject:newchatdataArray])
        //                        {
        //                            [getChatMessageArray addObjectsFromArray:newchatdataArray];
        //                        }
        //
        //                    }
        //                    dispatch_async(dispatch_get_main_queue(), ^{
        //                        [chatTableView reloadData];
        //                    });
        //                    if (!refreshTableFlag) {
        //                        if ([getChatMessageArray count]>0)
        //                        {
        //                            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        //                            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        //                        }
        //                    }else{
        //                        if(refreshTableFlag){
        //                            if ([getChatMessageArray count]>0)
        //                            {
        //                                int value = ([getChatMessageArray count]/20)-1;
        //                                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-(20*value) inSection:0];
        //                                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        //                            }
        //                        }
        //                    }
        //                }
        //                else
        //                {
        //                    [refreshControl endRefreshing];
        //
        //                    if(goBackAfterLoad){
        //                        //        [self.navigationController popViewControllerAnimated:YES];
        //                    }
        //                    if(afterAppendFlag){
        //                        afterAppendFlag = NO;
        //                    }if(aftersendMsgFlag){
        //                        aftersendMsgFlag=NO;
        //                    }
        //                }
        //            }
        //        }];
        //        [dataTask resume];
    }
}


-(void)receiveMessageEvent:(NSArray*)dataArray
{
    if ([[[dataArray objectAtIndex:0] objectForKey:@"receiver"]isEqualToString:[delegate.receiverdataArray objectAtIndex:1]])
    {
        if([[[[dataArray objectAtIndex:0] objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"normal"])
        {
            delegate.showNotificationFlag = NO;
            
            [self appendingData:[dataArray mutableCopy]];
        }
        if([[[[dataArray objectAtIndex:0] objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"image"])
        {
            NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
            [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
            delegate.showNotificationFlag = YES;
            NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
            [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
            [messagedetaildict setObject:[[response objectForKey:@"message"]objectForKey:@"view_url"] forKey:@"upload_image"];
            
            time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict setObject:messagedetaildict forKey:@"message"];
            [dict setObject:@"image" forKey:@"type"];
            
            [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
            [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
            [getChatMessageArray addObject:dict];
            [chatTableView reloadData];
            if ([getChatMessageArray count]>0)
            {
                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
            }
        }
        
        if([[[[dataArray objectAtIndex:0] objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"offer"])
        {
            NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
            [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
            NSMutableDictionary *dummyMsg = [[NSMutableDictionary alloc]init];
            [dummyMsg setObject:[[response objectForKey:@"message"]valueForKey:@"chatTime"] forKey:@"chatTime"];
            [dummyMsg setObject:@"" forKey:@"message"];
            [dummyMsg setObject:[[response objectForKey:@"message"]valueForKey:@"userImage"] forKey:@"userImage"];
            [dummyMsg setObject:[[response objectForKey:@"message"]valueForKey:@"userImage"] forKey:@"userImage"];
            
            
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict addEntriesFromDictionary:[response objectForKey:@"message"]];
            [dict setObject:dummyMsg forKey:@"message"];
            [dict setObject:@"offer" forKey:@"type"];
            [dict setObject:[response objectForKey:@"sender"] forKey:@"sender"];
            [dict setObject:@"1" forKey:@"item_status"];
            
            [dict setObject:[response objectForKey:@"receiver"] forKey:@"receiver"];
            [getChatMessageArray addObject:dict];
            [chatTableView reloadData];
            if ([getChatMessageArray count]>0)
            {
                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
            }
        }
        if ([[[[dataArray objectAtIndex:0]  objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"share_location"])
        {
            NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
            [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
            
            NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
            [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
            [messagedetaildict setObject:[[response objectForKey:@"message"]valueForKey:@"chatTime"] forKey:@"chatTime"];
            
            NSString *latEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lat"];
            
            NSString *lngEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lon"];
            [messagedetaildict setObject:latEiffelTower forKey:@"latitude"];
            [messagedetaildict setObject:lngEiffelTower forKey:@"longitude"];
            
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict setObject:messagedetaildict forKey:@"message"];
            [dict setObject:@"share_location" forKey:@"type"];
            [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
            [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
            [getChatMessageArray addObject:dict];
            [chatTableView reloadData];
            if ([getChatMessageArray count]>0)
            {
                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
            }
            
        }
        
        
    }
    
}

-(void)receiveTypingEvent:(NSArray*)dataArray
{
    if ([[[dataArray objectAtIndex:0] objectForKey:@"receiver"]isEqualToString:[delegate.receiverdataArray objectAtIndex:1]])
    {
        if ([[[dataArray objectAtIndex:0] objectForKey:@"message"]isEqualToString:@"type"])
        {
            [typingView setHidden:NO];
        }
        else
        {
            [typingView setHidden:YES];
        }
    }
}

#pragma mark send as we typing...
-(void)checkTheTextTyping:(NSTimer*)timer
{
    if ([[previousString objectAtIndex:0] length]!=0)
    {
        if ([[previousString objectAtIndex:0] length]==messageTextField.text.length)
        {
            NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
            [messagedict setObject:@"untype" forKey:@"message"];
            [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
            [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
            NSMutableArray *eventArray = [[NSMutableArray alloc]init];
            [eventArray addObject:messagedict];
            [socket emit:@"messageTyping" with:eventArray];
            if ([textFieldTimer isValid]) {
                [textFieldTimer invalidate];
            }
            textFieldTimer = nil;
        }
    }
    [previousString replaceObjectAtIndex:0 withObject:messageTextField.text];
}

//- (void) socketIO:(SocketIO *)socket onError:(NSError *)error
//{
////    if ([error code] == SocketIOUnauthorized) {
//        NSLog(@"not authorized");
////    } else {
//        NSLog(@"onError() %@", error);
////    }
//
//
//
//}
//
//- (void) reconnect {
//    socketIO.useSecure = YES;
////    [socketIO disconnectForced];
//    [socketIO connectToHost:chatURL onPort:8086];
//
//}
//
//- (void) socketIODidDisconnect:(SocketIO *)socket disconnectedWithError:(NSError *)error
//{
//    NSLog(@"socket.io disconnected. did error occur? %@", error);
//}
//
//-(void)socketIO:(SocketIO *)socket didReceiveMessage:(SocketIOPacket *)packet
//{
//    NSLog(@"Receive");
//}
//
//-(void)socketIO:(SocketIO *)socket didSendMessage:(SocketIOPacket *)packet
//{}

#pragma mark - TableViewDelegate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    @try{
        
        NSString * itemtitle;
        if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
        {
            itemtitle=@"";
        }else{
            itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
        }
        CGSize messageSize = [PTSMessagingCell messageSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
        if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"about"]){
            CGSize titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"about"],[delegate attributestringtostring:itemtitle]]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate attributestringtostring:itemtitle],[delegate.languageDict objectForKey:@"about"]]];
            }
            CGSize typMsgSize = [PTSMessagingCell typeMsgSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
            if(typMsgSize.height+15+10>80){
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+50;
            }else{
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+120;
            }
            
        }
        else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"offer"])
        {
            BOOL sent;
            if([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                sent = YES;
            }
            else
            {
                sent = NO;
            }
            if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_status"]intValue]==0)
            {
                return 80;
            }
            CGSize titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"send_offer_req"],[delegate attributestringtostring:itemtitle]]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate attributestringtostring:itemtitle],[delegate.languageDict objectForKey:@"Sendofferrequeston"]]];
            }
            CGSize typMsgSize = [PTSMessagingCell typeMsgSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
            
            
            if(typMsgSize.height+15+30>80)
            {
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"sendreceive"]&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==0)
                {
                    if (sent)
                    {
                        return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+40;
                    }
                    else
                    {
                        return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+50+25;
                        
                    }
                }
                
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"sendreceive"])
                {
                    return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+40;
                    
                }
                
                
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"accept"])
                {
                    if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"instant_buy"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"buynow_status"]intValue]==0&&sent==NO)
                    {
                        return 145;
                    }
                    else
                    {
                        return 105;
                    }
                }
                
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==2&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"decline"])
                {
                    return 105;
                }
                
            }
            else
            {
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"sendreceive"]&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==0)
                {
                    if (sent)
                    {
                        return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+95;
                    }
                    else
                    {
                        return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+100+25;
                    }
                }
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"sendreceive"])
                {
                    return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+95;
                }
                
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"accept"])
                {
                    if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"instant_buy"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"buynow_status"]intValue]==0&&sent==YES)
                    {
                        return 145;
                    }
                    else
                    {
                        return 105;
                    }
                }
                
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue]==2&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]isEqualToString:@"decline"])
                {
                    return 105;
                }
            }
        }
        else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"] || [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"])
        {
            if (indexPath.row!=0)
            {
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                
                NSTimeInterval pepoch = [[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * pdate = [NSDate dateWithTimeIntervalSince1970:pepoch];
                if (![[dateFormatter stringFromDate:pdate] isEqualToString:[dateFormatter stringFromDate:date]])
                {
                    return 200;
                }
                else
                {
                    return 180;
                }
            }
            else
            {
                return 200;
            }
            
        }
        else{
            if (indexPath.row!=0)
            {
                
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                
                NSTimeInterval pepoch = [[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * pdate = [NSDate dateWithTimeIntervalSince1970:pepoch];
                if (![[dateFormatter stringFromDate:pdate] isEqualToString:[dateFormatter stringFromDate:date]])
                    
                    //                if (![[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"]isEqualToString:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"]])
                {
                    return 50+messageSize.height + 2*[PTSMessagingCell textMarginVertical];
                }
                else
                {
                    return 30+ messageSize.height + 2*[PTSMessagingCell textMarginVertical];
                }
            }
            else
            {
                return 50+messageSize.height + 2*[PTSMessagingCell textMarginVertical];
            }
        }
    }
    @catch(NSException *E){
        NSLog(@"exception in MessageDetail height");
    }
    return  50;
}

-(void)configureCell:(id)cell atIndexPath:(NSIndexPath *)indexPath {
    PTSMessagingCell* ccell = (PTSMessagingCell*)cell;
    @try{
        
        [ccell.imageLoader setHidden:YES];
        [ccell.imageLoader setTag:99];
        [ccell.loadBG setHidden:YES];
        
        //check username and sender are equal
        if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"normal"])
        {
            ccell.type=@"message";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"])
                [ccell.messageLabel setTextAlignment:NSTextAlignmentRight];
        }
        else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"about"])
        {
            ccell.type=@"about";
            NSString * itemtitle;
            if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
            {
                itemtitle=@"";
            }else{
                itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
            }
            NSString * title=[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"about"],itemtitle];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                title=[NSString stringWithFormat:@"%@ %@",itemtitle,[delegate.languageDict objectForKey:@"about"]];
                
            }
            
            NSMutableAttributedString * string = [[NSMutableAttributedString alloc] initWithString:title];
            NSRange range = [title rangeOfString:itemtitle];
            [string addAttribute:NSForegroundColorAttributeName value:AppThemeColor range:range];
            ccell.titleLabel.attributedText = string;
            [ccell.avatarImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"offer"])
        {
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            ccell.type=@"offer";
            ccell.item_status = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_status"]intValue];
            if([[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]==nil||[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"]== [NSNull null])
            {
                ccell.offerStatus = @"";
            }
            else
            {
                ccell.offerStatus = [[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_type"];
            }
            ccell.offer_type =[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_status"]intValue];
            if ([ccell.offerStatus isEqualToString:@"sendreceive"])
            {
                
                NSString * itemtitle;
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
                {
                    itemtitle=@"";
                }else{
                    itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
                }
                NSString * title=[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"send_offer_req"],itemtitle];
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    title=[NSString stringWithFormat:@"%@ %@",itemtitle,[delegate.languageDict objectForKey:@"Sendofferrequeston"]];
                }
                NSMutableAttributedString * string = [[NSMutableAttributedString alloc] initWithString:title];
                NSRange range = [title rangeOfString:itemtitle];
                [string addAttribute:NSForegroundColorAttributeName value:AppThemeColor range:range];
               
                ccell.titleLabel.attributedText = string;
                [ccell.avatarImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"ItemTransparentImg.png"]];
                [ccell.avatarImageView.layer setMasksToBounds:YES];
                [ccell.priceLabel setText:[NSString stringWithFormat:@"%@ %@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_currency"],[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_price"]]];
                [ccell.acceptBtn setTag:indexPath.row];
                [ccell.acceptBtn addTarget:self action:@selector(offerAcceptBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
                [ccell.declineBtn setTag:indexPath.row];
                [ccell.declineBtn addTarget:self action:@selector(offerDeclineBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
            }
            
            if (ccell.offer_type==1&&[ccell.offerStatus isEqualToString:@"accept"])
            {
                if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"instant_buy"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"buynow_status"]intValue]==0)
                {
                    ccell.buyNow_Status=1;
                }
                else
                {
                    ccell.buyNow_Status = 0;
                }
                [ccell.accept_proImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"ItemTransparentImg.png"]];
                [ccell.accept_proImage.layer setMasksToBounds:YES];

                [ccell.acceptImage setImage:[UIImage imageNamed:@"tick-green.png"]];
                [ccell.acceptTitleLbl setText:[delegate.languageDict objectForKey:@"offer_accepted"]];
                [ccell.acceptPriceLbl setText:[NSString stringWithFormat:@"%@ %@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_currency"],[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_price"]]];
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                ccell.acceptTimeLbl.text = [self changeMonth:[dateFormatter stringFromDate:date]];
                if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"instant_buy"]intValue]==1&&[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"buynow_status"]intValue]==0)
                {
                    [ccell.offerBuyNowBtn setTag:indexPath.row];
                    [ccell.offerBuyNowBtn addTarget:self action:@selector(offerBuyNowBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
                }
            }
            else if (ccell.offer_type ==2&&[ccell.offerStatus isEqualToString:@"decline"])
            {
                [ccell.decline_proImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"ItemTransparentImg.png"]];
                [ccell.declineImage setImage:[UIImage imageNamed:@"Redclose.png"]];
                [ccell.declineTitleLbl setText:[delegate.languageDict objectForKey:@"offer_declined"]];
                [ccell.declinePriceLbl setText:[NSString stringWithFormat:@"%@ %@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_currency"],[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_price"]]];
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                ccell.declineTimeLbl.text = [self changeMonth:[dateFormatter stringFromDate:date]];
            }
            
            
            
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"]){
            ccell.type=@"image";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            if ([[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]isKindOfClass:[UIImage class]])
            {
                [ccell.ChatImageView setImage:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]];
                [ccell.imageLoader setHidden:NO];
                [ccell.imageLoader startAnimation];
                [ccell.loadBG setHidden:NO];
            }
            else
            {
                [ccell.ChatImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]]]placeholderImage:[UIImage imageNamed:@"ItemTransparentImg.png"]];
            }
            [ccell.ChatImageView setContentMode:UIViewContentModeScaleAspectFill];
            [ccell.ChatImageView setClipsToBounds:YES];
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"]){
            ccell.type=@"share_location";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            
            NSString *latEiffelTower = [NSString stringWithFormat:@"%f",[[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"]floatValue]];
            
            NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",[[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]floatValue]];

//            NSString *staticMapUrl = [NSString stringWithFormat:@"https://maps.google.com/maps/api/staticmap?markers=color:red|%@,%@&zoom=15&size=500x300&sensor=true&key=%@",latEiffelTower,lngEiffelTower,GOOGLE_API_KEY];

            NSString *staticMapUrl = [NSString stringWithFormat:@"https://maps.google.com/maps/api/staticmap?markers=color:red|%@,%@&zoom=15&size=500x300&sensor=true&key=%@",latEiffelTower,lngEiffelTower,delegate.googlemapkey];

            NSURL *mapUrl = [NSURL URLWithString:[staticMapUrl stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]]];
            NSLog(@"final mapURL %@",mapUrl);

            
            [ccell.ChatImageView sd_setImageWithURL:mapUrl placeholderImage:[UIImage imageNamed:@"ItemTransparentImg.png"]];
            
            //            ccell.ChatImageView.image = [UIImage imageWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",mapUrl]]]]; // sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",mapUrl]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        }
        
        
        ccell.cellwindowWidth = delegate.windowWidth;
        [ccell.timeLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
        [ccell.timeLabel setTextColor:CommentDaysTextColor];
        [ccell.messageLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [ccell.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [ccell.priceLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
        ccell.messageLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"];
        
        NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
        NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
        NSDateFormatter* df = [[NSDateFormatter alloc] init];
        [df setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"en_US"]];
        [df setTimeZone:[NSTimeZone systemTimeZone]];
        [df setDateFormat:@"yyyy-mm-dd hh:mm:ss"];
        
//        NSDate* newDate = [df dateFromString:[df stringFromDate:[NSDate date]]];
        [df setDateFormat:@"hh:mm a"];
//        newDate = [df stringFromDate:date];
        
        ccell.messagetimeLabel.text= [NSString stringWithFormat:@"%@", [df stringFromDate:date]];
        
        NSString * deviceLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
        NSDateFormatter * dateFormatterww = [NSDateFormatter new];
        NSLocale * locale = [[NSLocale alloc] initWithLocaleIdentifier:deviceLanguage];
        
        [dateFormatterww setDateFormat:@"dd MMMM, EEEE"];
        [dateFormatterww setLocale:locale];
        
//        NSString * dateString = [dateFormatterww stringFromDate:[NSDate date]];
        
        
        if (indexPath.row!=0)
        {
            NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
            
            NSTimeInterval pepoch = [[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * pdate = [NSDate dateWithTimeIntervalSince1970:pepoch];
            if (![[dateFormatter stringFromDate:pdate] isEqualToString:[dateFormatter stringFromDate:date]])
                
                //            if (![[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"]isEqualToString:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"]])
            {
                ccell.showTime = YES;
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                NSLog(@"dateFormatter%@",[self changeMonth:[dateFormatter stringFromDate:date]]);
                
                ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
                
                
                //                NSDateFormatter *timeFormatter = [[NSDateFormatter alloc]init];
                //                timeFormatter.dateFormat = @"HH:mm";
                //
                //                NSLocale *twelveHourLocale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"];
                //                timeFormatter.locale = twelveHourLocale;
                //
                //                NSString *dateString = [timeFormatter stringFromDate: date];
                //
                
                
                
                //                UIView *firstview;
                //                firstview.frame = CGRectMake((delegate.windowWidth/2), 3, (delegate.windowWidth/2)-10, 5);
                //                firstview.backgroundColor= [UIColor greenColor];
                //
                //                [ccell.timeLabel addSubview:firstview];
                //                ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
                [ccell.timeLabel setHidden:NO];
            }
            else
            {
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                ccell.timeLabel.text = [dateFormatter stringFromDate:date];
                ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
                
                ccell.showTime = NO;
                //                UIView *firstview;
                //                firstview.frame = CGRectMake((delegate.windowWidth/2), 3, (delegate.windowWidth/2)-10, 5);
                //                firstview.backgroundColor= [UIColor greenColor];
                //
                //                [ccell.timeLabel addSubview:firstview];
                //                ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
                [ccell.timeLabel setHidden:YES];
            }
        }
        else
        {
            NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
            ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
            
            NSLog(@"dateFormatter%@",[self changeMonth:[dateFormatter stringFromDate:date]]);
            
            ccell.showTime = YES;
            //            ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
            [ccell.timeLabel setHidden:NO];
        }
        [ccell setBackgroundColor:BackGroundColor];
    }
    @catch(NSException *e){
        NSLog(@"Exception in Cell updation");
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [getChatMessageArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* cellIdentifier = @"messagingCell";
    PTSMessagingCell * cell = (PTSMessagingCell*) [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[PTSMessagingCell alloc] initMessagingCellWithReuseIdentifier:cellIdentifier];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [self configureCell:cell atIndexPath:indexPath];
    [cell setBackgroundColor:clearcolor];
    return cell;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

#pragma mark  TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"details %@",[getChatMessageArray objectAtIndex:indexPath.row]);
    if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"]){
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict valueForKey:@"alert"]
                                     message:[delegate.languageDict valueForKey:@"location_view_alert"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict valueForKey:@"yes"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        if ([[UIApplication sharedApplication] canOpenURL: [NSURL URLWithString:@"comgooglemaps:"]]) {
                                            NSString *urlString = [NSString stringWithFormat:@"http://maps.google.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlString] options:@{} completionHandler:nil];

                                        } else {
                                            NSString *string = [NSString stringWithFormat:@"http://maps.google.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:string] options:@{} completionHandler:nil];

                                    
                                        }
                                    }];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict valueForKey:@"no"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                  NSString* directionsURL = [NSString stringWithFormat:@"http://maps.apple.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                        
                                        if ([[UIApplication sharedApplication] respondsToSelector:@selector(openURL:options:completionHandler:)]) {
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString: directionsURL] options:@{} completionHandler:^(BOOL success) {}];
                                        } else {
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString: directionsURL] options:@{} completionHandler:nil];
                                        }
                                    }
                                    ];

        [alert addAction:yesButton];
        [alert addAction:noButton];
        [self presentViewController:alert animated:YES completion:nil];
        
      
       
 
    }
    else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"]&&![[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]isKindOfClass:[UIImage class]])
    {
        
        NSMutableArray * array = [NSMutableArray new];
        [array addObject:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]];
        
        NSMutableArray *photosarray = [NSMutableArray new];
        [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
        
        IDMPhotoBrowser *browser = [[IDMPhotoBrowser alloc] initWithPhotos:photosarray];
        browser.delegate = self;
        browser.displayCounterLabel = YES;
        browser.displayActionButton = NO;
        browser.displayDoneButton = YES;
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
        [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
    }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"offer"]||[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"about"]){
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        [self productDetaiPageNavigation:[[getChatMessageArray objectAtIndex:indexPath.row] objectForKey:@"item_id"]];
    }
    
}

-(void)productDetaiPageNavigation:(NSString*)itemId
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        self.itemID = itemId;
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
//        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,itemId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode]];
        
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,itemId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode]];

        
        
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
                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                        [temp addEntriesFromDictionary:responseDictionary];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                        [itemDetailArray removeAllObjects];
                        [itemDetailArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        [self performSelectorOnMainThread:@selector(pageRedirection) withObject:nil waitUntilDone:YES];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    }
}

#pragma mark  Redirect to itemDetail
-(void) pageRedirection
{
    int tag =0;
    int viewCount =[[[itemDetailArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[itemDetailArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[itemDetailArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [itemDetailArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
            
        }
    }
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:itemDetailArray selectedIndex:tag];
    itemDetailPageObj.product_Id = self.itemID;
    NSLog(@"StreamUrl: %@",[[itemDetailArray objectAtIndex:tag]objectForKey:@"stream_name"]);
    if (![[[itemDetailArray objectAtIndex:tag]objectForKey:@"stream_name"]isEqualToString:@""]){
        itemDetailPageObj.videoPage = @"true";
    }else{
        itemDetailPageObj.videoPage = @"false";
    }
    itemDetailPageObj.refreshInfo = ^(BOOL shouldRefresh) {
        if (shouldRefresh) {
            // Code to refresh information
            NSLog(@"Refreshing information");
        } else {
            NSLog(@"Not refreshing information");
        }
    };
    [self.navigationController pushViewController:itemDetailPageObj animated:YES];
    [itemDetailPageObj release];
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    
}

#pragma mark - TextFieldDelegate

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}
- (BOOL)canBecomeFirstResponder
{
    return YES;
}

- (void)textViewDidBeginEditing:(UITextView *)textView
{
    [textView setEditable:YES];
    [messageTextField setEditable:YES];
    messageTextField.autocorrectionType = UITextAutocorrectionTypeYes;
    if (textView.textColor==[UIColor lightGrayColor])
    {
        textView.text = @"";
        textView.textColor = headercolor;
    }
    [textView becomeFirstResponder];
}

- (void)textViewDidEndEditing:(UITextView *)textView
{
    if ([textView.text isEqualToString:@""]) {
        textView.text = [delegate.languageDict objectForKey:@"writemessage"];
        textView.textColor = [UIColor lightGrayColor]; //optional
    }
    [textView resignFirstResponder];
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender
{
    if(action == @selector(cut:) ||
       action == @selector(copy:) ||
       action == @selector(paste:)) return NO;
    return [self respondsToSelector:action];
    
    //    if (action == @selector(copy:) || action == @selector(selectAll:) || action == @selector(paste:))
    //        return YES;
    //    return [super canPerformAction:action withSender:sender];
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{


    const char * _char = [text cStringUsingEncoding:NSUTF8StringEncoding];
    int isBackSpace = strcmp(_char, "\b");
    if (isBackSpace == -8)
    {
        return YES;
    }
    if([textView.text length]<500){
        if([textView.text length]>0){
            NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
            if([lastChar isEqualToString:@" "]){
                if([text isEqualToString:lastChar]){
                    return NO;
                }
            }
        }
        const char * _char = [text cStringUsingEncoding:NSUTF8StringEncoding];
        int isBackSpace = strcmp(_char, "\b");
        if( ![text isEqualToString:[text stringByTrimmingCharactersInSet:[NSCharacterSet newlineCharacterSet]]] ) {
            [textView resignFirstResponder];
            return NO;
        }
        else  if (isBackSpace == -8)
        {
            return YES;
        }
        else if([[textView text] length] > messageMAX_LENGTH)
        {
            return NO;
        }
    }else{
        return NO;
    }
    return YES;
}

-(BOOL)textViewShouldEndEditing:(UITextView *)textView
{
    return YES;
}
- (void)textViewDidChange:(UITextView *)textView
{
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    [messagedict setObject:@"type" forKey:@"message"];
    [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    NSMutableArray *eventArray = [[NSMutableArray alloc]init];
    [eventArray addObject:messagedict];
    [socket emit:@"messageTyping" with:eventArray];
    
    if (!textFieldTimer)
    {
        textFieldTimer = [NSTimer scheduledTimerWithTimeInterval:1.0f
                                                          target:self
                                                        selector:@selector(checkTheTextTyping:)
                                                        userInfo:nil
                                                         repeats:YES];
    }
}

#pragma mark  FrameChanges

-(void)keyboardFrameDidChange:(NSNotification*)notification{
    NSDictionary* info = [notification userInfo];
    kKeyBoardFrame = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    if (is_iPhoneX) {
        
        if (kKeyBoardFrame.origin.y <800){
            [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-150,delegate.windowWidth, 50)];
        }else{
            [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-160,delegate.windowWidth, 50)];
        }
        [templateScrollview setFrame:CGRectMake(0, messageView.frame.origin.y-50, delegate.windowWidth, 50)];
//        [typingView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-195,delegate.windowWidth,25)];
        [typingView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-260,delegate.windowWidth,25)];
        [chatTableView setFrame:CGRectMake(0,0,delegate.windowWidth,kKeyBoardFrame.origin.y-200)];
    }else{
        [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-126,delegate.windowWidth, 50)];
        [templateScrollview setFrame:CGRectMake(0, messageView.frame.origin.y-50, delegate.windowWidth, 50)];
        [typingView setFrame:CGRectMake(0,templateScrollview.frame.origin.y-25,delegate.windowWidth,25)];
        [chatTableView setFrame:CGRectMake(0,0,delegate.windowWidth,kKeyBoardFrame.origin.y-196)];
    }
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
    [UIView commitAnimations];
}

-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}


-(void)locationShareBtnTapped
{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [delegate.languageDict valueForKey:@"alert"];
        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:title
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                                        
                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else{
    PickLocation * locationMapViewObj =[[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
    locationMapViewObj.view_from = @"chat";
    locationMapViewObj.delegate = self;
    [self.navigationController pushViewController:locationMapViewObj animated:NO];
    [locationMapViewObj release];
    }
}
-(void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    LocationShareFlag = YES;
    [self renderSnapshotForLocation:lat lng:lng];
}
-(void)addImgBtnTapped
{

    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        
        // Cancel button tappped.
        
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"camera"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        
        [self cameraBtnTapped];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"gallery"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        
        // OK button tapped.
        [self galleryBtnTapped];
    }]];
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
}

-(void)cameraBtnTapped
{
    
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if(status == AVAuthorizationStatusAuthorized) {
        if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
            NSArray *media = [UIImagePickerController
                              availableMediaTypesForSourceType: UIImagePickerControllerSourceTypeCamera];
            
            if ([media containsObject:(NSString*)kUTTypeImage] == YES) {
                UIImagePickerController *picker = [[UIImagePickerController alloc] init];
                picker.sourceType = UIImagePickerControllerSourceTypeCamera;
                //picker.cameraCaptureMode = UIImagePickerControllerCameraCaptureModePhoto;
                [picker setMediaTypes:[NSArray arrayWithObject:(NSString *)kUTTypeImage]];
                
                picker.delegate = self;
                
                picker.navigationBar.barStyle = UIBarStyleDefault;
                [self presentViewController:picker animated:YES completion:Nil];
                //[picker release];
                
            }
            else {

                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:@"Unsupported!"
                                             message:@"Camera does not support photo capturing."
                                             preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:@"ok"
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                                
                                            }
                                            ];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
            }
            
        }
        else
        {

            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:@"Unavailable!"
                                         message:@"This device does not have a camera."
                                         preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:@"ok"
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                            
                                        }
                                        ];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
        }
    } else if(status == AVAuthorizationStatusDenied){
        // denied
        NSLog(@"Granted access2");

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"allow_access_camera"]
                                     message:[delegate.languageDict objectForKey:@"Not have permission to access camera"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Allow"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        //Handle your yes please button action here
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];

                                    }];
        [alert addAction:yesButton];
        
        [self presentViewController:alert animated:YES completion:nil];
        
        
    } else if(status == AVAuthorizationStatusRestricted){
        // restricted
        NSLog(@"Granted access3");
        
    } else if(status == AVAuthorizationStatusNotDetermined){
        // not determined
        NSLog(@"Granted access4");
        
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if(granted){
                NSLog(@"Granted access");
            } else {
                NSLog(@"Not granted access");
            }
        }];
    }
    
    
}

-(void) galleryBtnTapped
{
    UIImagePickerController *picker ;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary])
    {
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    }
    else
    {
        picker.sourceType = UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    
    [self presentViewController:picker animated:YES completion:nil];
}


-(void) imagePickerController:(UIImagePickerController *)picker    didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *image;
    image=(UIImage *)[info valueForKey:UIImagePickerControllerOriginalImage];
    [self dismissViewControllerAnimated:YES completion:^{
        
        [delegate.chatImgarray replaceObjectAtIndex:0 withObject:image];
        NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
        [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
        [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
        [messagedetaildict setObject:image forKey:@"upload_image"];
        
        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
        [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
        NSMutableDictionary *dict = [NSMutableDictionary new];
        [dict setObject:messagedetaildict forKey:@"message"];
        [dict setObject:@"image" forKey:@"type"];
        [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"receiver"];
        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"sender"];
        [getChatMessageArray addObject:dict];
        [chatTableView reloadData];
        if ([getChatMessageArray count]>0)
        {
            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        }
        int selectedIndex = (int)[getChatMessageArray count];
        UIImage *image=[self scaleAndRotateImage:[delegate.chatImgarray objectAtIndex:0]];
        [self encodePhotoInBackground:image :selectedIndex];
        
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void)imageUpload
{
    //    [self startLoadig];
    //    ImgChatFlag = YES;
    //    // delegate.ChatImgURL = imageUrl;
    //
    //    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    //
    //    //send first, User untyped--> user typing hide on otherside
    //
    //    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    //    [messagedict setObject:@"untype" forKey:@"message"];
    //    [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    //    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    ////    [socketIO sendEvent:@"messageTyping" withData:messagedict];
    //
    //    //Before send > check validation
    //
    //    NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
    //    NSDate * currentDate = [NSDate date];
    //    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    //
    //    //[messagedetaildict setObject:messageTextField.text forKey:@"message"];
    //    [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    //    [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    //    //            [messagedetaildict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
    //    [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
    //
    //    [dict setObject:messagedetaildict forKey:@"message"];
    //    [dict setObject:@"image" forKey:@"type"];
    //    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    //    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    //    [socketIO sendEvent:@"message" withData:dict];
    //    [self sendappendingData:dict];
    //
    //    NSLog(@"%@",dict);
    //
    //    //[self performSelectorInBackground:@selector(encodePhotoInBackground:) withObject:[self scaleAndRotateImage:[delegate.chatImgarray objectAtIndex:0]],3];
    
    
    
}
#pragma mark Rotate
- (UIImage *)scaleAndRotateImage:(UIImage *)image
{
    int kMaxResolution = 640; // Or whatever
    CGImageRef imgRef = image.CGImage;
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    if (width > kMaxResolution || height > kMaxResolution)
    {
        CGFloat ratio = width/height;
        if (ratio > 1)
        {
            bounds.size.width = kMaxResolution;
            bounds.size.height = roundf(bounds.size.width / ratio);
        }
        else
        {
            bounds.size.height = kMaxResolution;
            bounds.size.width = roundf(bounds.size.height * ratio);
        }
    }
    CGFloat scaleRatio = bounds.size.width / width;
    CGSize imageSize = CGSizeMake(CGImageGetWidth(imgRef), CGImageGetHeight(imgRef));
    CGFloat boundHeight;
    UIImageOrientation orient = image.imageOrientation;
    switch(orient) {
            
        case UIImageOrientationUp: //EXIF = 1
            transform = CGAffineTransformIdentity;
            break;
            
        case UIImageOrientationUpMirrored: //EXIF = 2
            transform = CGAffineTransformMakeTranslation(imageSize.width, 0.0);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown: //EXIF = 3
            transform = CGAffineTransformMakeTranslation(imageSize.width, imageSize.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationDownMirrored: //EXIF = 4
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.height);
            transform = CGAffineTransformScale(transform, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeftMirrored: //EXIF = 5
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, imageSize.width);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeft: //EXIF = 6
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.width);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored: //EXIF = 7
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeScale(-1.0, 1.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        case UIImageOrientationRight: //EXIF = 8
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, 0.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
        default:
            [NSException raise:NSInternalInconsistencyException format:@"Invalid image orientation"];
    }
    UIGraphicsBeginImageContext(bounds.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (orient == UIImageOrientationRight || orient == UIImageOrientationLeft) {
        CGContextScaleCTM(context, -scaleRatio, scaleRatio);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, scaleRatio, -scaleRatio);
        CGContextTranslateCTM(context, 0, -height);
    }
    
    CGContextConcatCTM(context, transform);
    
    CGContextDrawImage(UIGraphicsGetCurrentContext(), CGRectMake(0, 0, width, height), imgRef);
    UIImage *imageCopy = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return imageCopy;
}

#pragma mark  Upload Img Data

- (void)encodePhotoInBackground:(UIImage*)image :(int)selectedIndex
{
    CGFloat compression = 0.9f;
    CGFloat maxCompression = 0.1f;
    int maxFileSize = 250*500;
    NSData *imageData = UIImageJPEGRepresentation(image, compression);
    while ([imageData length] > maxFileSize && compression > maxCompression)
    {
        compression -= 0.1;
        imageData = UIImageJPEGRepresentation(image, compression);
    }
    //[self performSelectorOnMainThread:@selector(saveImageData:) withObject:imageData waitUntilDone:NO];
    [self saveImageData:imageData :selectedIndex];
}

- (void)saveImageData:(NSData*)imageData :(int)selectedIndex
{
    UIImage * image = [UIImage imageWithData:imageData];
    //    [self startLoading];
    [self uploadImages:image :selectedIndex];
}


-(void) getReceiverDetails:(NSString *)userid{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,userid];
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
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"]){
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSString *  allow_Call = [responseDictionary valueForKeyPath:@"result.show_mobile_no"];
                    if ([allow_Call isEqualToString:@"true"]) {
                  NSString *  phonenumber = [responseDictionary valueForKeyPath:@"result.mobile_no"];
                    if (phonenumber != (id)[NSNull null] && phonenumber.length != 0 ){
                        if (![phonenumber isEqualToString:@""]&& ![phonenumber isEqualToString:@"<null>"]) {
                            [[NSUserDefaults standardUserDefaults] setObject:phonenumber forKey:@"msg_call_no"];
                            [[NSUserDefaults standardUserDefaults] synchronize];
                            callBtn.hidden = false;
                        }
                    };
                    }

                });
            }
        }
    }];
    [dataTask resume];
}
- (void) uploadImages:(UIImage *)img :(int)selectIndex
{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:@"chat" forKey:@"type"];
    
    NSLog(@"%@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          dispatch_async(dispatch_get_main_queue(), ^{
                                              
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"responseDictionary-> %@",responseDictionary);
                                              delegate.ChatImgURL = [[responseDictionary objectForKey:@"Image"] objectForKey:@"View_url"];
                                              NSMutableDictionary *tempArray = [NSMutableDictionary new];
                                              [tempArray addEntriesFromDictionary:[getChatMessageArray objectAtIndex:selectIndex-1]];
                                              [[tempArray objectForKey:@"message"]setObject:[[responseDictionary objectForKey:@"Image"] objectForKey:@"View_url"] forKey:@"upload_image"];
                                              [getChatMessageArray replaceObjectAtIndex:selectIndex-1 withObject:tempArray];
                                              
                                              [chatTableView reloadData];
                                              if ([getChatMessageArray count]>0)
                                              {
                                                  NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                                                  [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                                              }
                                              
                                              
                                              [self performSelectorOnMainThread:@selector(imageSendToSettingApi:) withObject:responseDictionary waitUntilDone:YES];
                                              
                                          });
                                      }];
    [dataTask resume];
    
}


-(void)imageSendToSettingApi:(NSMutableDictionary *)uploadedImage
{
    /* ImgChatFlag = YES;
     // delegate.ChatImgURL = imageUrl;
     
     NSMutableDictionary *dict = [NSMutableDictionary dictionary];
     
     //send first, User untyped--> user typing hide on otherside
     
     NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
     [messagedict setObject:@"untype" forKey:@"message"];
     [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
     [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
     [socketIO sendEvent:@"messageTyping" withData:messagedict];
     
     //Before send > check validation
     
     NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
     NSDate * currentDate = [NSDate date];
     time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
     
     //[messagedetaildict setObject:messageTextField.text forKey:@"message"];
     [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
     [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
     //            [messagedetaildict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
     [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
     
     [dict setObject:messagedetaildict forKey:@"message"];
     [dict setObject:@"image" forKey:@"type"];
     [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
     [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
     [socketIO sendEvent:@"message" withData:dict];
     [self sendappendingData:dict];
     
     NSLog(@"%@",dict);*/
    
    NSString *imageUrl = [[uploadedImage objectForKey:@"Image"]objectForKey:@"Name"];
    NSString *viewUrl  = [[uploadedImage objectForKey:@"Image"]objectForKey:@"View_url"];
    
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    
    time_t unixTime1 = (time_t) [[NSDate date] timeIntervalSince1970];
    
    [messagedict setObject:[NSString stringWithFormat:@"%@",[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    [messagedict setObject:@"" forKey:@"message"];
    
    //            [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
    [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime1] forKey:@"chatTime"];//photo
    [messagedict setObject:@"image" forKey:@"type"];
    [messagedict setObject:viewUrl forKey:@"view_url"];
    [messagedict setObject:@"" forKey:@"lat"];
    [messagedict setObject:@"" forKey:@"lon"];
    [messagedict setObject:@"2" forKey:@"messageContent"];
    
    [dict setObject:messagedict forKey:@"message"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    [dict setObject:@"0" forKey:@"offerId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:dict];
    [socket emit:@"message" with:msgArray];
    
    
    
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=image&message=&created_date=%ld&source_id=0&current_latitude=&current_longitude=&image_url=%@&chat_type=normal",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],unixTime,imageUrl];
    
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


-(void)offerAcceptBtnTapped:(id)sender
{
    if(!ifUserBlock)
    {
        [self startLoadig];
        int index = (int)[sender tag];
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@offerstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&offer_id=%@&status=accept&chat_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[getChatMessageArray objectAtIndex:index]objectForKey:@"offer_id"],[chatIDValue objectAtIndex:0]];
        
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
                        [getChatMessageArray removeAllObjects];
                        NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
                        [messagedict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
//                        NSDate * currentDate = [NSDate date];
                        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
                        
                        [messagedict setObject:@"" forKey:@"message"];
                        [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
                        [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
                        //            [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
                        [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
                        
                        [messagedict setObject:@"offer" forKey:@"type"];
                        [messagedict setObject:@"1" forKey:@"messageContent"];
                        [messagedict setObject:@"" forKey:@"lat"];
                        [messagedict setObject:@"" forKey:@"lon"];
                        [messagedict setObject:@"" forKey:@"view_url"];
                        
                        [dict setObject:messagedict forKey:@"message"];
                        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
                        [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
                        [dict setObject:[[responseDictionary objectForKey:@"result"]objectForKey:@"offer_id"] forKey:@"offerId"];
                        
                        
                        NSMutableArray *msgArray = [[NSMutableArray alloc]init];
                        [msgArray addObject:dict];
                        [socket emit:@"message" with:msgArray];
                        [self getChatDataForRefersh];
                        
                        
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:@"Error"
                                                     message:[responseDictionary objectForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                        
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action)
                                                    {
                                                        [self stopLoading];
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                    });
                }
            }
        }];
        [dataTask resume];
    }
}

-(void)getChatDataForRefersh
{
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=normal&source_id=0&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate.receiverdataArray objectAtIndex:0]];
    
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
                NSMutableArray * newchatdataArray = [[NSMutableArray alloc]init];
                [newchatdataArray addObjectsFromArray:getChatMessageArray];
                [getChatMessageArray removeAllObjects];
                [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
                
                if(![getChatMessageArray containsObject:newchatdataArray])
                {
                    [getChatMessageArray addObjectsFromArray:newchatdataArray];
                }
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [chatTableView reloadData];
                    if ([getChatMessageArray count]>0)
                    {
                        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                    }
                    [self stopLoading];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(void)offerDeclineBtnTapped:(id)sender
{
    if(!ifUserBlock)
    {
        [self startLoadig];
        int index = (int)[sender tag];
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@offerstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&offer_id=%@&status=decline&chat_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[getChatMessageArray objectAtIndex:index]objectForKey:@"offer_id"],[chatIDValue objectAtIndex:0]];
        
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
                        [getChatMessageArray removeAllObjects];
                        NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
                        [messagedict addEntriesFromDictionary:[responseDictionary objectForKey:@"result"]];
                        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
//                        NSDate * currentDate = [NSDate date];
                        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
                        
                        [messagedict setObject:@"" forKey:@"message"];
                        [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
                        [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
                        //            [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
                        [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
                        
                        [messagedict setObject:@"offer" forKey:@"type"];
                        [messagedict setObject:@"1" forKey:@"messageContent"];
                        [messagedict setObject:@"" forKey:@"lat"];
                        [messagedict setObject:@"" forKey:@"lon"];
                        [messagedict setObject:@"" forKey:@"view_url"];
                        
                        [dict setObject:messagedict forKey:@"message"];
                        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
                        [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
                        [dict setObject:[[responseDictionary objectForKey:@"result"]objectForKey:@"offer_id"] forKey:@"offerId"];
                        
                        
                        NSMutableArray *msgArray = [[NSMutableArray alloc]init];
                        [msgArray addObject:dict];
                        [socket emit:@"message" with:msgArray];
                        [self getChatDataForRefersh];
                        
                        
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    }
}


-(void)offerBuyNowBtnTapped:(id)sender
{
    if(!ifUserBlock)
    {
        [self startLoadig];
        [self.view setUserInteractionEnabled:NO];
        int index = (int)[sender tag];
        NSLog(@"%@",[getChatMessageArray objectAtIndex:index]);
        
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
//        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,[[getChatMessageArray objectAtIndex:index]objectForKey:@"item_id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode]];
        
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@&offer_id=%@",restAuth,[[getChatMessageArray objectAtIndex:index]objectForKey:@"item_id"],[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode],[[getChatMessageArray objectAtIndex:index]objectForKey:@"offer_id"]];

        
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
                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                        [temp addEntriesFromDictionary:responseDictionary];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                        if ([[[[[responseDictionary objectForKey:@"result"]objectForKey:@"items"]objectAtIndex:0] objectForKey:@"item_approve"]intValue]==0)
                        {
                            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"]
                                                                                                message:[delegate.languageDict objectForKey:@"Product waiting for admin approval"]preferredStyle: UIAlertControllerStyleAlert];
                            UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"]
                                                                                  style: UIAlertActionStyleDestructive
                                                                                handler: ^(UIAlertAction *action) {
                                                                                    [self.navigationController popToRootViewControllerAnimated:YES];
                                                                                }];
                            [controller addAction: alertAction];
                            [self presentViewController: controller animated: YES completion: nil];
                        }
                        else
                        {
                            [delegate.detailPageArray removeAllObjects];
                          [delegate.detailPageArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"items"]];
                            delegate.detailArraySelectedIndex = 0;
                            [offerProductDetailDict addEntriesFromDictionary:defaultDict];
                            [self getShippingDetails:index];
                        }
                        
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self stopLoading];
                        UIAlertController * alert = [UIAlertController
                                                     alertControllerWithTitle:@"Sorry"
                                                     message:[responseDictionary objectForKey:@"message"] preferredStyle:UIAlertControllerStyleAlert];
                        
                        UIAlertAction* yesButton = [UIAlertAction
                                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                    style:UIAlertActionStyleDefault
                                                    handler:^(UIAlertAction * action)
                                                    {
                                                        [self stopLoading];
                                                    }];
                        [alert addAction:yesButton];
                        [self presentViewController:alert animated:YES completion:nil];
                        [self.view setUserInteractionEnabled:YES];
                    });
                }
            }
        }];
        [dataTask resume];
    }
}

-(void)getShippingDetails:(int)index
{
    delegate.offerPayment = YES;
    delegate.offer_price = [[getChatMessageArray objectAtIndex:index]objectForKey:@"offer_price"];
    delegate.offer_id = [[getChatMessageArray objectAtIndex:index]objectForKey:@"offer_id"];

    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getShippingAddress",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[getChatMessageArray objectAtIndex:index]objectForKey:@"item_id"]];
    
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
            NSMutableDictionary * buynowDict = [[NSMutableDictionary alloc]init];
            NSMutableArray *itemArray = [[NSMutableArray alloc]init];
            [itemArray addObjectsFromArray:[[offerProductDetailDict objectForKey:@"result"]objectForKey:@"items"]];
            [buynowDict setObject:[itemArray objectAtIndex:0] forKey:@"item"];
            [buynowDict setObject:@"" forKey:@"address"];
            [delegate.buynowArray removeAllObjects];
            [delegate.buynowArray addObject:buynowDict];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.view setUserInteractionEnabled:YES];
                    
                    [self stopLoading];
                    [self redirecttoSelectShipping];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }else if ([[responseDictionary objectForKey:@"message"]isEqualToString:@"Product already sold out"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    UIAlertController * alert = [UIAlertController
                                                 alertControllerWithTitle:@"Sorry"
                                                 message:[delegate.languageDict objectForKey:@"Product already sold out"]preferredStyle:UIAlertControllerStyleAlert];
                    
                    UIAlertAction* yesButton = [UIAlertAction
                                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * action)
                                                {
                                                    [self stopLoading];
                                                }];
                    [alert addAction:yesButton];
                    [self presentViewController:alert animated:YES completion:nil];
                    
                });
                
            }
            else{
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.view setUserInteractionEnabled:YES];
                    [self stopLoading];
                    [self redirecttoaddShipping];
                });
            }
        }
    }];
    [dataTask resume];
    [self.view setUserInteractionEnabled:YES];
    
}

-(void) redirecttoSelectShipping
{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
                selectShipping * ShowAddressPageObj = [[selectShipping alloc]init];
                [self.navigationController pushViewController:ShowAddressPageObj animated:YES];
                [ShowAddressPageObj release];
    }
}
-(void) redirecttoaddShipping
{
    NSUserDefaults * defaultuser = [NSUserDefaults standardUserDefaults];
    if ([defaultuser objectForKey:@"USERID"]!=NULL)
    {
        
        
        AddressScrollPage * addeditAddressObj = [[AddressScrollPage alloc]init];
        addeditAddressObj.checkaddres = @"new";
        [self.navigationController pushViewController:addeditAddressObj animated:YES];
        [addeditAddressObj release];

//                AddEditAddress * addeditAddressObj = [[AddEditAddress alloc]initWithNibName:@"AddEditAddress" bundle:nil];
//                addeditAddressObj.isFirst = true;
//
//                NSMutableArray * newaddress = [[NSMutableArray alloc] init];
//                [addeditAddressObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
//                [self.navigationController pushViewController:addeditAddressObj animated:YES];
//                [addeditAddressObj release];
        
        
    }
}

#pragma  mark - Dealloc and memory Warning


- (void)dealloc {
    [MainView release];
    [super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}


@end
