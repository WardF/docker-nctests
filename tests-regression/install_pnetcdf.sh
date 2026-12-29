#!/bin/bash
#
# Utility bottle script to take  argument and install pnetcdf.
#

NCCOMP=""
NUMPROC=""
TARGDIR=""
PNETCDFVER="1.15.1"

dohelp() {
    echo -e ""
    echo -e "Usage: $0 [options]"
    echo -e "Options:\n"

    echo -e "\t-c | --compiler:\tCompiler to use."
    echo -e "\t\tOptions:\n\t\to gcc\n\t\to clang\n\t\to mpicc"
    echo -e "\t-h | --help:\t\tShow this help."
    echo -e "\t-j | --cpus:\t\tNumber of processors to use (default: $(nproc))"
    echo -e "\t-p | --pncver:\t\tVersion of pnetcdf to install (mpicc only)(default: 1.15.1)"
    echo -e "\t-t | --targdir:\t\tTarget directory to install to (default ${TARGDIR})"
    echo -e ""  
    echo -e "Example:"
    echo -e "\t$ $0 -j 4 -c gcc -t /usr/local"
    echo -e ""
}
##
# Show help by default, if invoked with no arguemtns.
##
if [ $# -lt 1 ]; then
    dohelp
    exit
fi
ALLARGS="$@"
LONGARGS=$(getopt -o c:hj:p:t: --long compiler:,help,cpus:,pncver:,targdir: -- "$@")

#echo "LONGARGS: ${LONGARGS}"
eval set -- $LONGARGS

while :
do
    case $1 in
        -c | --compiler)
            NCCOMP="$2"
            if [ "x${NCCOMP}" = "xmpicc" ]; then
                DOPAR=TRUE
                H5PAROPT="--enable-parallel"
                H5PAROPT_CMAKE="-DHDF5_ENABLE_PARALLEL=TRUE"
                PNETCDFARG="--enable-pnetcdf"                
            fi
            shift 2
            ;;                  
        -h | --help)
            dohelp
            exit
            ;;
        -j | --cpus)
            NUMPROC="$2"
            shift 2
            ;;
        -p | --pncver)
            PNETCDFVER="$2"
            shift 2
            ;;
        -t | --targdir)
            TARGDIR="$2"
            shift 2
            ;;
       --) shift; break ;;
        *) 
            dohelp
            echo "XXXXX"
            echo $1
            shift;
            break
            ;;
    esac
done


PNDIR="pnetcdf-${PNETCDFVER}"
PNFILE="${PNDIR}.tar.gz"
PNURL="https://parallel-netcdf.github.io/Release/${PNFILE}"
if [ ! -f "${PNFILE}" ]; then
    echo -e "\t\to Fetching ${PNURL}"
    wget "${PNURL}"
else
    echo -e "\t\to File ${PNFILE} exists."
fi

echo -e "\to pNetCDF ONLY"
tar -zxf "${PNFILE}"
cd "${PNDIR}"
autoreconf -if 
CFLAGS="${CFLAGS}" CC="${NCCOMP}" ./configure ${BUILDARGAC} --prefix="${TARGDIR}"
make -j "${NUMPROC}"

make install -j "${NUMPROC}"
make clean -j "${NUMPROC}"
cd ..
rm -rf "${PNDIR}"