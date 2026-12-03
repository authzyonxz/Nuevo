

#ifndef FF_SANDBOX_H
#define FF_SANDBOX_H

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, FFSandboxBackend) {
    FFSandboxBackendUnsupported = -1,
    FFSandboxBackendKernel      = 0,
    FFSandboxBackendBadQuery    = 1,
    FFSandboxBackendWorseQuery  = 2,
};

FFSandboxBackend FFSandboxCurrentBackend(void);
NSString *FFSandboxBackendName(FFSandboxBackend backend);
NSString *FFSandboxBackendNameCurrent(void);

BOOL FFSandboxOSIsSupported(void);

NSString *FFSandboxUnsupportedReason(void);

int64_t FFSandboxGrantPath(NSString *path, BOOL writable, int *_Nullable errorCode);

void FFSandboxReleaseHandle(int64_t handle);

BOOL FFSandboxAccessActive(void);

BOOL FFSandboxActivate(NSString **_Nullable detailOut);

void FFSandboxWaitForActivation(void);

void FFSandboxClearKernelCrashGuard(void);

BOOL FFSandboxInvalidateCaches(void);

BOOL FFSandboxHostIsMobileHouseArrest(void);

/*! Non-nil quando a assinatura não combina com o backend desta versão do iOS:
    com.apple.mobile.MobileHouseArrest só funciona no bad_query (26.0–26.6.1);
    worse_query (26.7+/27.x) exige bundle id próprio + App Group. */
NSString * _Nullable FFSandboxIdentityMismatchMessage(void);

/*! Non-nil quando o worse_query está no backend mas a assinatura não traz
    App Group (ex.: .p12 + wildcard, ou bundle id com.apple.* que o signer não
    consegue transformar em App Group). Explica o que fazer em vez de deixar
    cada grant falhar com -4/-6. */
NSString * _Nullable FFSandboxSignatureMismatchMessage(void);

/*! Liga/desliga o curto-circuito de grants depois de N falhas -6/-8 seguidas. */
/*! Tenta o caminho exato e, se o kernel recusar (-6), os ancestrais até 4
    níveis acima. Retorna handle >= 0 e grava em outPath qual caminho foi aceito.
    Usado quando o extension do container-root é recusado mas um subdiretório
    (Documents, Library, ...) é aceito. */
int64_t FFSandboxGrantWithAncestors(NSString *path, BOOL writable, NSString * _Nullable * _Nullable grantedPath);

BOOL FFSandboxGrantsBlocked(void);
void FFSandboxResetGrantState(void);

/*! MHA-C2 lease: com identidade MobileHouseArrest o containermanagerd entrega
    o container com a extensÃ£o jÃ¡ ativada. Enquanto a lease cobre o caminho,
    nenhum token de worse_query/bad_query Ã© necessÃ¡rio â€” Ã© o fallback para as
    builds em que todo grant de container estrangeiro volta -6 (iOS 27.2.1). */
NSString *_Nullable FFSandboxAcquireContainerLease(NSString *bundleID, int containerClass);
BOOL FFSandboxLeaseCoversPath(NSString *path);

NSString *_Nullable FFSandboxAppGroup(void);

BOOL FFSandboxPerformWithGrant(NSString *directory,
                               BOOL writable,
                               NSError *_Nullable (^body)(void),
                               NSError *_Nullable *_Nullable error);

NS_ASSUME_NONNULL_END

#endif
